// LiteConvert FFmpeg.wasm bridge (UMD / classic script friendly via dynamic import)
(function () {
  let ffmpeg = null;
  let loading = null;
  let aborted = false;

  async function ensureFFmpeg(onLog) {
    if (ffmpeg) return ffmpeg;
    if (loading) return loading;
    loading = (async () => {
      const base = "https://cdn.jsdelivr.net/npm/@ffmpeg/ffmpeg@0.12.10/dist/esm";
      const utilBase = "https://cdn.jsdelivr.net/npm/@ffmpeg/util@0.12.1/dist/esm";
      const coreURL = "https://cdn.jsdelivr.net/npm/@ffmpeg/core@0.12.6/dist/esm/ffmpeg-core.js";
      const wasmURL = "https://cdn.jsdelivr.net/npm/@ffmpeg/core@0.12.6/dist/esm/ffmpeg-core.wasm";

      const { FFmpeg } = await import(base + "/ffmpeg.js");
      const { toBlobURL } = await import(utilBase + "/index.js");
      const instance = new FFmpeg();
      instance.on("log", ({ message }) => {
        if (onLog) onLog(message);
      });
      await instance.load({
        coreURL: await toBlobURL(coreURL, "text/javascript"),
        wasmURL: await toBlobURL(wasmURL, "application/wasm"),
      });
      ffmpeg = instance;
      window.FFmpeg = instance;
      return instance;
    })();
    try {
      return await loading;
    } finally {
      loading = null;
    }
  }

  window.__liteConvertFFmpegCancel = function () {
    aborted = true;
    try {
      if (ffmpeg) ffmpeg.terminate();
    } catch (_) {}
    ffmpeg = null;
  };

  /**
   * @param {string} inputName
   * @param {Uint8Array} inputBytes
   * @param {string[]} args
   * @param {string} outputName
   * @returns {Promise<Uint8Array>}
   */
  window.__liteConvertFFmpeg = async function (inputName, inputBytes, args, outputName) {
    aborted = false;
    const ff = await ensureFFmpeg();
    if (aborted) throw new Error("已取消");

    // Clean previous virtual files best-effort
    try { await ff.deleteFile(inputName); } catch (_) {}
    try { await ff.deleteFile(outputName); } catch (_) {}

    await ff.writeFile(inputName, inputBytes);
    // args should be full ffmpeg argv without "ffmpeg" binary name
    let code;
    try {
      code = await ff.exec(Array.from(args));
    } catch (err) {
      const msg = (err && err.message) ? err.message : String(err);
      throw new Error("FFmpeg 执行异常: " + msg);
    }
    if (aborted) throw new Error("已取消");
    if (code !== 0) {
      throw new Error(
        "FFmpeg 执行失败 (code=" + code + ")。当前 WASM 核心可能不支持所选编码，可尝试 webm/wav 或更简单参数。"
      );
    }
    const data = await ff.readFile(outputName);
    // data may be Uint8Array or string
    if (typeof data === "string") {
      return new TextEncoder().encode(data);
    }
    return data instanceof Uint8Array ? data : new Uint8Array(data);
  };

  console.info("[LiteConvert] ffmpeg bridge ready");
})();