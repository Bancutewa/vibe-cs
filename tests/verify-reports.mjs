import { readdir, readFile } from 'node:fs/promises';
import { resolve, join } from 'node:path';
import assert from 'node:assert/strict';

const folder = resolve(process.argv[2] ?? 'build/reports');
const files = (await readdir(folder)).filter(n => /^run-.*\.json$/.test(n));
assert(files.length > 0, 'No real benchmark reports found');
const seen = new Set();
for (const name of files) {
  const r = JSON.parse(await readFile(join(folder, name), 'utf8'));
  const times = r.samples.map(s => s.frame_ms).sort((a,b)=>a-b);
  assert(times.length > 0);
  assert(times.every(t => Number.isFinite(t) && t > 0));
  const sum = times.reduce((a,b)=>a+b,0);
  const low = fraction => { const count = Math.max(1, Math.ceil(times.length*fraction)); return 1000/(times.slice(-count).reduce((a,b)=>a+b,0)/count); };
  const near = (a,b) => assert(Math.abs(a-b) <= Math.max(0.0001,Math.abs(b)*0.000001), `${a} != ${b}`);
  near(r.summary.average_fps, times.length*1000/sum);
  near(r.summary.one_percent_low_fps, low(0.01));
  near(r.summary.point_one_percent_low_fps, low(0.001));
  near(r.summary.minimum_fps, 1000/times.at(-1));
  near(r.summary.measured_seconds, sum/1000);
  assert.equal(r.graphics.vsync, false);
  if (r.project_version) {
    assert(r.resolution.width>0 && r.resolution.height>0);
    assert(r.camera_fov_degrees>=65 && r.camera_fov_degrees<=115);
    assert.equal(r.physics_ticks_per_second,60);
  }
  assert(r.samples.every(s=>s.gpu_utilization_percent===null));
  assert(r.samples.every(s=>s.gpu_ms===null || s.gpu_ms>0));
  assert(r.samples.every(s=>s.cpu_utilization_percent===null || (s.cpu_utilization_percent>=0 && s.cpu_utilization_percent<=100)));
  if (r.official) {
    assert.equal(r.validation_only, false);
    assert(r.warmup_seconds>=10 && r.requested_seconds>=60 && r.summary.measured_seconds>=60);
    assert(r.summary.mean_draw_calls>0 && r.summary.mean_triangles>0);
  }
  const expectedBots = r.scenario_index===2 ? 10 : [3,5,6].includes(r.scenario_index) ? 20 : 0;
  assert(r.samples.every(s=>s.active_bots===expectedBots));
  const csv = await readFile(join(folder,name.replace(/\.json$/,'.csv')),'utf8');
  assert.equal(csv.trim().split(/\r?\n/).length, times.length+1);
  seen.add(r.scenario_index);
  console.log(`PASS ${name}: ${r.summary.average_fps.toFixed(2)} FPS; ${times.length} frames; ${r.summary.measured_seconds.toFixed(3)} s; official=${r.official}`);
}
if (process.argv.includes('--require-suite')) assert.equal(seen.size,7,'Not all seven scenarios completed');
console.log(`Verified ${files.length} report(s), ${seen.size}/7 scenario(s).`);
