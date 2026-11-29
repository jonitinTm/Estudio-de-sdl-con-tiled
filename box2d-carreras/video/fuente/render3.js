const { chromium } = require('playwright'); const fs = require('fs'); const { spawn } = require('child_process');
(async () => {
  const dir = process.argv[2], tlf = process.argv[3], audf = process.argv[4], out = process.argv[5], crf = process.argv[6] || '27';
  const tl = JSON.parse(fs.readFileSync(tlf)); const total = Math.ceil(tl.total * 30);
  const ff = spawn('ffmpeg', ['-loglevel', 'error', '-y', '-f', 'image2pipe', '-framerate', '30', '-c:v', 'mjpeg', '-i', '-', '-i', audf,
    '-c:v', 'libx264', '-preset', 'slow', '-tune', 'animation', '-crf', crf, '-pix_fmt', 'yuv420p', '-c:a', 'aac', '-b:a', '96k', '-movflags', '+faststart', '-shortest', out], { stdio: ['pipe', 'inherit', 'inherit'] });
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 1280, height: 720 } });
  p.on('pageerror', e => console.log('PE', e.message));
  await p.goto('file://' + dir + '/video2.html'); await p.evaluate(() => fontsReady()); await p.evaluate(t => setTimeline(t), tl);
  const t0 = Date.now();
  for (let i = 0; i < total; i += 20) {
    const frames = await p.evaluate(([i, k]) => renderFrames(i, k, 0.93), [i, Math.min(20, total - i)]);
    for (const f of frames) { const buf = Buffer.from(f.split(',')[1], 'base64'); if (!ff.stdin.write(buf)) await new Promise(r => ff.stdin.once('drain', r)); }
  }
  ff.stdin.end(); await new Promise(r => ff.on('close', r)); await b.close(); console.log(`${out}: ${total} frames, ${Math.round((Date.now() - t0) / 1000)}s`);
})();
