// Raw 1080x1920 game screenshots for the Google Play listing (tools/make_store_screens.py frames them).
//   node tools/store_screenshots.mjs http://localhost:8765/ <raw_dir> [only,these]
import { chromium } from '/opt/node22/lib/node_modules/playwright/index.mjs';
const [,, url, out, only] = process.argv;
const browser = await chromium.launch();
async function fresh(setup) {
  const page = await browser.newPage({ viewport: { width: 360, height: 640 }, deviceScaleFactor: 3 });
  page.on('pageerror', e => console.log('PAGEERROR', e.message));
  await page.clock.install({ time: new Date('2026-10-21T10:00:00') }); // a Wednesday: no Fair
  await page.goto(url + 'index.html?reset&nointro');
  await page.clock.runFor(1200);
  await page.evaluate(() => {
    if (!tutorial.done) endTutorial(); tutorial.done = true; story.intro = true;
    daily.lastDay = today(); guides.done = GUIDES.map(g => g.id);
    window.syncStory = () => {}; storyQueue.length = 0; window.checkOffers = () => {}; window.toast = () => {};
    closeDialog();
  });
  await page.clock.runFor(400);
  await page.evaluate(`window.MID = ${MID.toString()}`);
  if (setup) await page.evaluate(setup);
  return page;
}
// A player some way in: lands open, the first areas fixed, money and gems to show.
const MID = () => {
  quests.level = 9; quests.xp = Math.round(xpToNext(9) * 0.6);
  ['barn', 'farm', 'hay', 'fert'].forEach(l => { unlocks[l] = true; });
  TASKS.filter(t => ['barnyard', 'henhouse'].includes(t.zone)).forEach(t => { if (!restoration.done.includes(t.id)) restoration.done.push(t.id); });
  restoration.zonesOpen = ZONES.filter(zoneOpen).map(z => z.id);
  res.money = 4820; res.gems = 135; res.energy = 100; maxTier = 6;
};
const SHOTS = {
  // Clara fixes a job; the person it's for stands by her and cheers.
  fix: async () => {
    const job = process.env.JOB || 'farm82';
    const page = await fresh(MID);
    await page.evaluate(job => {
      const t = TASKS.find(t => t.id === job);
      unlocks[t.land] = true;
      const zs = landZones(t.land), zi = zs.findIndex(z => z.id === t.zone);
      zs.slice(0, zi).forEach(z => zoneTasks(z.id).forEach(x => { if (!restoration.done.includes(x.id)) restoration.done.push(x.id); }));
      const deps = id => (TASKS.find(x => x.id === id).after || []).forEach(a => { if (!restoration.done.includes(a)) { restoration.done.push(a); deps(a); } });
      deps(t.id);
      zoneTasks(t.zone).filter(x => x.id !== t.id).slice(0, 9).forEach(x => { if (!restoration.done.includes(x.id)) restoration.done.push(x.id); });
      restoration.zonesOpen = ZONES.filter(zoneOpen).map(z => z.id);
      let i = 40; t.needs.forEach(n => { if (n.item) { const b = needBoard(n); for (let k = 0; k < n.n; k++) grids[b][i++] = TOOLS[n.item] ? { tier: n.tier, chain: n.item } : { tier: n.tier }; } });
      checkTasks(); goTo('map'); closeDialog();
    }, job);
    await page.clock.runFor(1500);
    await page.evaluate(job => { goFix(TASKS.find(t => t.id === job).land, job); }, job);
    await page.clock.runFor(2500);
    await page.addStyleTag({ content: '#scene-map .side-btn { visibility: hidden !important; }' }); // the zoom cuts them in half
    await page.evaluate(job => { closeDialog(); fixJob(job); }, job);
    await page.clock.runFor(+(process.env.AT || 1500));
    return page;
  },
  // The Barn board: orders asking for two or three things, some already on the board.
  board: async () => {
    const page = await fresh(() => {
      MID(); quests.level = 8;
      for (let k = 0; k < 60; k++) { initTown(false); if (npcs.filter(n => n.request && n.request.mode === 'barn' && reqTiers(n.request).length > 1).length >= 2) break; }
      goTo('barn');
      const g = grids.barn; g.fill(null);
      g[0] = { type: 'shop', level: FIRST_WORKING_LEVEL + 1 }; g[1] = { tier: 1, chain: 'tools' };
      // What the first order wants, on the board (its ticks show); the rest are things nobody asked for.
      const first = npcs.find(n => n.request && n.request.mode === 'barn' && reqTiers(n.request).length > 1);
      const wanted = new Set(npcs.flatMap(n => (n.request && n.request.mode === 'barn' ? reqTiers(n.request) : [])));
      const spots = [8, 15, 21];
      reqTiers(first.request).forEach((t, k) => { g[spots[k]] = { tier: t }; });
      const filler = [0, 1, 2, 3, 4, 5, 6].filter(t => !wanted.has(t));
      const pattern = [0, 1, 2, 0, 1, 0, 2, 1, 0, 1, 2, 0, 1, 2, 0, 1, 0, 2, 1, 2, 0, 1, 2, 1, 0, 2, 1, 0];
      let k = 0;
      for (let i = 2; i < 30; i++) if (!g[i]) g[i] = { tier: filler[Math.min(filler.length - 1, pattern[k++ % pattern.length])] };
      // The rest as on a real board: crates to open, a few cobwebbed finds.
      for (let i = 30; i < g.length; i++) g[i] = [33, 40, 45].includes(i) ? { tier: 5, web: true } : { type: 'box', hidden: { tier: 1 + (i % 3) } };
      ensureToolboxes();
      refreshBoard('barn'); closeDialog();
    });
    await page.clock.runFor(1200);
    return page;
  },
  note: async () => {
    const page = await fresh(MID);
    await page.evaluate(() => { goTo('map'); closeDialog(); playScene('📖 Chapter 3', STORY_BEATS.big5.slice(3)); });
    await page.clock.runFor(1200);
    return page;
  },
  // A late Flower Garden board: the chain from a seed to the rarest bloom.
  flowers: async () => {
    const page = await fresh(() => {
      MID(); quests.level = 15; unlocks.flower = true; unlocks.aqua = true; maxTier = 11;
      TASKS.filter(t => t.land === 'flower').slice(0, 30).forEach(t => restoration.done.push(t.id));
      initTown(false);
      // One mid-sized flower order (a late one pays six figures).
      npcs.forEach(n => { if (n.request && n.request.mode === 'flower') n.request = null; });
      const asker = npcs.find(n => n.id === 'poppy');
      asker.request = { mode: 'flower', tiers: [6, 4], rewardMoney: Math.round(AREAS.flower.pay * (tierValue(6) + tierValue(4))), rewardXp: orderXp(6) + orderXp(4), rewardProducer: false };
      goTo('flower');
      const g = grids.flower, top = NAMES.flower.length - 1; g.fill(null);
      g[0] = { type: 'shop', level: FIRST_WORKING_LEVEL + 2 };
      const lay = [null, 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 2, 3, 1, 4, 0, 6, 5, 3, 7, 2, 8, 1, 4, 3, 9, 0, 5, 2, 6, 1, 3];
      lay.forEach((t, i) => { if (t !== null && !g[i]) g[i] = { tier: Math.min(top, t) }; });
      for (let i = lay.length; i < g.length; i++) g[i] = { type: 'box', hidden: { tier: 1 + (i % 3) } };
      ensureToolboxes();
      refreshBoard('flower'); closeDialog();
    });
    await page.clock.runFor(1200);
    return page;
  },
  night: async () => {
    const page = await fresh(MID);
    await page.evaluate(() => { goTo('map'); closeDialog(); setNight(true); playScene('🌙', STORY_BEATS.hay52); });
    await page.clock.runFor(4000);
    return page;
  },
  letter: async () => {
    const page = await fresh(MID);
    await page.evaluate(() => { goTo('map'); closeDialog(); playScene('✉️', STORY_BEATS.barn10.slice(1)); });
    await page.clock.runFor(1200);
    return page;
  },
  town: async () => {
    const page = await fresh(() => { MID(); TASKS.filter(t => t.land === 'town').slice(0, 4).forEach(t => restoration.done.push(t.id)); });
    await page.evaluate(() => {
      goTo('map'); closeDialog();
      const v = document.querySelector('#scene-map .world-view'), st = v.querySelector('.world-stage'), [bx, by, bw, bh] = plotBox('town'), { x0, y0, w, h } = WORLD_BOX;
      v.scrollLeft = (bx + bw * 0.5 - x0) / w * st.offsetWidth - v.clientWidth / 2;
      v.scrollTop = (by + bh * 0.55 - y0) / h * st.offsetHeight + st.offsetTop - v.clientHeight / 2;
      v.dispatchEvent(new Event('scroll'));
    });
    await page.clock.runFor(2500);
    return page;
  },
};
for (const [name, make] of Object.entries(SHOTS)) {
  if (only && !only.split(',').includes(name)) continue;
  const page = await make();
  await page.screenshot({ path: `${out}/${name}.png` });
  console.log('shot', name);
  await page.close();
}
await browser.close();
