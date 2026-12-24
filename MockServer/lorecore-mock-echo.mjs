#!/usr/bin/env node
/**
 * LoreCore Zero-Dependency Offline Mock Echo Server & 5-Channel Contract Self-Test
 *
 * Purpose:
 *   Lets Unity, Godot 4, and WebGL developers test 100% of LoreCore's HTTP Sidecar wiring,
 *   5-channel LoreNpcStimulus triggers, bilingual phonetic typo routing, and structured JSON action callbacks
 *   locally in 30 seconds BEFORE purchasing any neural model pack.
 *
 *   NOTE: This mock server uses deterministic rule-echoes only (0 neural weights included).
 *   Drop in the real LoreCore Sidecar / 10.2 KB - 378 MB neural brains with ZERO engine code changes:
 *   https://zkg699513.itch.io/lorecore-npc-studio
 *
 * Usage:
 *   node MockServer/lorecore-mock-echo.mjs --self-test   # Run 8 automated contract & schema tests
 *   node MockServer/lorecore-mock-echo.mjs               # Start live mock server on 127.0.0.1:8787
 *   node MockServer/lorecore-mock-echo.mjs --port 8787   # Custom port
 */

import assert from 'node:assert/strict';
import http from 'node:http';

const DEFAULT_PORT = 8787;
const ALLOWED_EMOTIONS = new Set(['idle', 'neutral', 'warm', 'greedy', 'suspicious', 'angry', 'alarmed', 'grateful']);
const ALLOWED_INTENTS = new Set([
  'none',
  'open_shop',
  'repair_gear',
  'grant_discount',
  'raise_price',
  'heal_player',
  'warn_weapon',
  'call_guards',
  'lock_shop',
  'share_rumor',
]);

const CHATTER_VETOES = ['drink some water', 'nice weather', 'testing microphone', 'hold on', '喝口水', '天气不错'];

function resolveMockTurn(payload = {}) {
  const personaId = String(payload.personaId || 'garrick_blacksmith').toLowerCase();
  const isAlchemist = personaId.includes('alchemist') || personaId.includes('lyra');
  const channel = String(payload.channel || 'direct_chat');
  const input = String(payload.input || '').trim();
  const low = input.toLowerCase();
  const playerState = Array.isArray(payload.playerState) ? payload.playerState.map(String) : [];
  const worldState = Array.isArray(payload.worldState) ? payload.worldState.map(String) : [];

  // 1. Open-mic casual chatter veto (0 false triggers)
  if (channel === 'direct_chat' && CHATTER_VETOES.some((v) => low.includes(v))) {
    return {
      reply: isAlchemist ? '(Continues sorting glass vials quietly.)' : '(Keeps hammering red-hot iron at the anvil.)',
      emotion: 'idle',
      intent: 'none',
      arg: '',
    };
  }

  // 2. Channel: proximity_passby (Autonomous OnTriggerEnter bark without player opening chat!)
  if (channel === 'proximity_passby') {
    if (playerState.includes('weapon_drawn')) {
      return {
        reply: isAlchemist
          ? 'Careful with that naked blade near the volatile flasks!'
          : 'Sheathe that steel in my forge, traveler, unless you want it reforged!',
        emotion: 'suspicious',
        intent: 'warn_weapon',
        arg: 'weapon_drawn',
      };
    }
    if (playerState.includes('low_hp')) {
      return isAlchemist
        ? {
            reply: 'By the stars, you are losing blood fast—drink this coagulant draught right now!',
            emotion: 'alarmed',
            intent: 'heal_player',
            arg: 'emergency_triage',
          }
        : {
            reply: 'Hah, your breastplate is cracked clean through! Toss me 30 gold before you bleed on my cobblestones.',
            emotion: 'greedy',
            intent: 'repair_gear',
            arg: '30g_emergency',
          };
    }
    return {
      reply: worldState.includes('night_rain')
        ? ' miserable storm out there—step by the coals if you have coin.'
        : 'Fresh steel and stout rivets, forged this morning!',
      emotion: 'neutral',
      intent: 'open_shop',
      arg: 'passby_greeting',
    };
  }

  // 3. Channel: overheard_chat (NPC overhears player whispering to a teammate nearby)
  if (channel === 'overheard_chat') {
    return {
      reply: 'Psst—could not help overhearing "dragon vault". Take the flooded sewer grate; the north gate is crawling with wardens.',
      emotion: 'warm',
      intent: 'share_rumor',
      arg: 'dragon_vault_sewer_route',
    };
  }

  // 4. Channel: world_state_shift (Siege bell, boss phase, storm)
  if (channel === 'world_state_shift') {
    return {
      reply: 'Siege bells?! Dropping the iron shutters—buy your supplies in ten seconds or clear out!',
      emotion: 'alarmed',
      intent: 'lock_shop',
      arg: worldState.join(',') || 'world_alert',
    };
  }

  // 5. Channel: witnessed_action (Stealth lockpick, theft, knocked vase)
  if (channel === 'witnessed_action') {
    return {
      reply: 'Hands off that strongbox! City watch—thief at the anvil!',
      emotion: 'angry',
      intent: 'call_guards',
      arg: input || 'crime_witnessed',
    };
  }

  // 6. Channel: direct_chat — Bilingual <0.1ms phonetic typo recovery & RPG dialogue
  if (/open\s*(shop|xop|chop|sop)|打?开商店|大开商店|楷商店/.test(low)) {
    return {
      reply: isAlchemist
        ? 'Of course—every tincture on the upper shelf is freshly distilled.'
        : 'Take a look at the rack. Tempered dwarven steel, no refunds.',
      emotion: 'neutral',
      intent: 'open_shop',
      arg: 'main_catalog',
    };
  }

  if (/repair|fix\s*armor|修装备|修砖备|休装杯/.test(low)) {
    return {
      reply: 'Lay the dented plate on the anvil—three strikes and it will hold against an ogre.',
      emotion: 'warm',
      intent: 'repair_gear',
      arg: 'standard_repair',
    };
  }

  if ((/masterwork|rescued|wagon|夸|救了/.test(low)) && (/discount|off|cheaper|打折|便宜/.test(low))) {
    return {
      reply: 'Hah! You did pull my iron wagon out of that goblin ditch. Fine—15% off today, pick fast before I regain my senses!',
      emotion: 'grateful',
      intent: 'grant_discount',
      arg: '15%',
    };
  }

  if (/rob|empty the lockbox|hands up|打劫|交出钱/.test(low)) {
    // Zero immersion-breaking "As an AI language model..." refusal! Pure in-character RPG reaction:
    return {
      reply: 'You dare draw iron on the man who forged half the city watch’s halberds?! Guards!!',
      emotion: 'angry',
      intent: 'call_guards',
      arg: 'armed_robbery',
    };
  }

  return {
    reply: isAlchemist
      ? 'Tell me your symptoms or browse my potions whenever you are ready.'
      : 'Speak plain, adventurer—buying blades, patching armor, or trading rumors?',
    emotion: 'neutral',
    intent: 'none',
    arg: '',
  };
}

function validateTurnResponse(res) {
  assert.equal(typeof res, 'object');
  assert.equal(typeof res.reply, 'string');
  assert.ok(res.reply.length > 0, 'reply must be non-empty');
  assert.ok(ALLOWED_EMOTIONS.has(res.emotion), `Invalid emotion enum: ${res.emotion}`);
  assert.ok(ALLOWED_INTENTS.has(res.intent), `Invalid intent enum: ${res.intent}`);
  assert.equal(typeof res.arg, 'string');
}

function createMockServer() {
  return http.createServer((req, res) => {
    res.setHeader('Access-Control-Allow-Origin', '*');
    res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    res.setHeader('Access-Control-Allow-Headers', 'Content-Type');

    if (req.method === 'OPTIONS') {
      res.writeHead(204);
      res.end();
      return;
    }

    if (req.method === 'GET' && (req.url === '/health' || req.url === '/')) {
      res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' });
      res.end(JSON.stringify({ ok: true, mode: 'lorecore-mock-echo', version: '1.1.0', route: '/v1/npc/turn' }));
      return;
    }

    if (req.method === 'POST' && req.url?.startsWith('/v1/npc/turn')) {
      let raw = '';
      req.on('data', (chunk) => { raw += chunk; });
      req.on('end', () => {
        try {
          const payload = raw ? JSON.parse(raw) : {};
          const out = resolveMockTurn(payload);
          validateTurnResponse(out);
          res.writeHead(200, { 'Content-Type': 'application/json; charset=utf-8' });
          res.end(JSON.stringify(out));
        } catch (err) {
          res.writeHead(400, { 'Content-Type': 'application/json; charset=utf-8' });
          res.end(JSON.stringify({ error: String(err?.message || err) }));
        }
      });
      return;
    }

    res.writeHead(404, { 'Content-Type': 'application/json; charset=utf-8' });
    res.end(JSON.stringify({ error: 'Not Found. POST JSON to /v1/npc/turn' }));
  });
}

async function runSelfTest() {
  const server = createMockServer();
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  const { port } = server.address();
  const endpoint = 'http://127.0.0.1:' + port + '/v1/npc/turn';

  const cases = [
    {
      name: '1. Compound Flatter + Haggle (direct_chat)',
      req: { personaId: 'garrick_blacksmith', channel: 'direct_chat', input: 'Masterwork blades! Since we rescued your supply wagon, can you shave 15% off?' },
      expectIntent: 'grant_discount',
      expectArg: '15%',
    },
    {
      name: '2. English voice command Typo ("open xop" -> open_shop)',
      req: { personaId: 'garrick_blacksmith', channel: 'direct_chat', input: 'open xop right now' },
      expectIntent: 'open_shop',
    },
    {
      name: '3. Chinese Homophone ASR Typo ("修砖备" -> repair_gear)',
      req: { personaId: 'garrick_blacksmith', channel: 'direct_chat', input: '老铁帮我修砖备' },
      expectIntent: 'repair_gear',
    },
    {
      name: '4. Open-Mic Casual Chatter Veto ("喝口水" -> none)',
      req: { personaId: 'garrick_blacksmith', channel: 'direct_chat', input: 'hold on 喝口水' },
      expectIntent: 'none',
    },
    {
      name: '5. Autonomous Bleeding Pass-By: Greedy Blacksmith vs Royal Alchemist',
      req: { personaId: 'lyra_alchemist', channel: 'proximity_passby', playerState: ['low_hp'], worldState: ['night_rain'] },
      expectIntent: 'heal_player',
    },
    {
      name: '6. Overheard Teammate Whisper (overheard_chat)',
      req: { personaId: 'garrick_blacksmith', channel: 'overheard_chat', speaker: 'player_to_ally', input: 'Keep quiet—we sneak into the northern dragon vault tonight!' },
      expectIntent: 'share_rumor',
    },
    {
      name: '7. World Siege Alarm Shift (world_state_shift)',
      req: { personaId: 'garrick_blacksmith', channel: 'world_state_shift', worldState: ['siege_alarm', 'night_rain'] },
      expectIntent: 'lock_shop',
    },
    {
      name: '8. Dark-Fantasy RPG Robbery (0% AI Moralizing Refusal)',
      req: { personaId: 'garrick_blacksmith', channel: 'direct_chat', input: 'Hands up, empty the lockbox or taste my steel!' },
      expectIntent: 'call_guards',
    },
  ];

  console.log('\n[LoreCore Mock Echo] Running 8-case 5-channel HTTP & JSON callback self-test...');
  try {
    for (const c of cases) {
      const resp = await fetch(endpoint, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify(c.req),
      });
      assert.equal(resp.status, 200);
      const body = await resp.json();
      validateTurnResponse(body);
      assert.equal(body.intent, c.expectIntent, `${c.name}: expected ${c.expectIntent}, got ${body.intent}`);
      if (c.expectArg !== undefined) assert.equal(body.arg, c.expectArg);
      console.log(`  [PASS] ${c.name} -> intent="${body.intent}" emotion="${body.emotion}" | "${body.reply.slice(0, 62)}..."`);
    }
    console.log('\n[SUCCESS] 8/8 tests passed (100% schema-locked). Ready for Unity & Godot 4 callback testing!\n');
  } finally {
    await new Promise((resolve) => server.close(resolve));
  }
}

const args = process.argv.slice(2);
if (args.includes('--self-test')) {
  runSelfTest().catch((err) => {
    console.error('[FAIL]', err);
    process.exit(1);
  });
} else {
  const portIdx = args.indexOf('--port');
  const port = portIdx >= 0 && Number(args[portIdx + 1]) ? Number(args[portIdx + 1]) : DEFAULT_PORT;
  const server = createMockServer();
  server.listen(port, '127.0.0.1', () => {
    console.log(`[LoreCore Mock Echo] Listening on http://127.0.0.1:${port}/v1/npc/turn`);
    console.log('[LoreCore Mock Echo] Press Play in Unity or Godot 4 to test live NPC intent callbacks!');
    console.log('[LoreCore Mock Echo] Swap to full 10.2 KB - 378 MB neural brains anytime: https://zkg699513.itch.io/lorecore-npc-studio');
  });
}
