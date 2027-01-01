import { deflateSync } from 'node:zlib';

/** Draws small PNG pictures in code, so the demo data needs no photos of real people or places. */

const crcTable = Array.from({ length: 256 }, (_, n) => {
  let c = n;
  for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
  return c >>> 0;
});

const crc = (bytes) => {
  let c = 0xffffffff;
  for (const byte of bytes) c = crcTable[(c ^ byte) & 255] ^ (c >>> 8);
  return (c ^ 0xffffffff) >>> 0;
};

const chunk = (type, data) => {
  const body = Buffer.concat([Buffer.from(type), data]);
  const out = Buffer.alloc(body.length + 8);
  out.writeUInt32BE(data.length, 0);
  body.copy(out, 4);
  out.writeUInt32BE(crc(body), body.length + 4);
  return out;
};

/** `colourAt(x, y)` gets coordinates from 0 to 1 and returns [red, green, blue]. */
const png = (size, colourAt) => {
  const rows = Buffer.alloc(size * (size * 3 + 1));
  for (let y = 0; y < size; y++) {
    for (let x = 0; x < size; x++) {
      rows.set(colourAt(x / size, y / size).map(Math.round), y * (size * 3 + 1) + 1 + x * 3);
    }
  }
  const header = Buffer.alloc(13);
  header.writeUInt32BE(size, 0);
  header.writeUInt32BE(size, 4);
  header.set([8, 2, 0, 0, 0], 8);
  return Buffer.concat([
    Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]),
    chunk('IHDR', header),
    chunk('IDAT', deflateSync(rows, { level: 9 })),
    chunk('IEND', Buffer.alloc(0)),
  ]);
};

const mix = (a, b, t) => a.map((v, i) => v + (b[i] - v) * Math.min(1, Math.max(0, t)));
const distance = (x, y, cx, cy) => Math.hypot(x - cx, y - cy);

/** A plain head-and-shoulders figure. */
export const avatar = ({ background, skin, hair, shirt }) =>
  png(256, (x, y) => {
    if (distance(x, y, 0.5, 0.46) < 0.19 && !(y < 0.38 && distance(x, y, 0.5, 0.3) < 0.2)) return skin;
    if (distance(x, y, 0.5, 0.4) < 0.23 && y < 0.55) return hair;
    if (Math.abs(x - 0.5) < 0.07 && y > 0.6 && y < 0.72) return skin;
    if (((x - 0.5) / 0.36) ** 2 + ((y - 1.02) / 0.34) ** 2 < 1) return shirt;
    return background;
  });

/** Layered hills under a sun or moon. */
export const hills = ({ top, bottom, sun, sunAt, near, far }) =>
  png(720, (x, y) => {
    for (let layer = 4; layer >= 0; layer--) {
      const ridge =
        0.5 + layer * 0.1 + 0.05 * Math.sin(x * (5 + layer * 2) + layer * 1.7) + 0.02 * Math.sin(x * 17 + layer);
      if (y > ridge) return mix(far, near, layer / 4);
    }
    if (distance(x, y, ...sunAt) < 0.09) return sun;
    return mix(top, bottom, y * 1.6);
  });

/** A sun going down over the sea. */
export const sea = ({ top, bottom, sun, water, foam }) =>
  png(720, (x, y) => {
    const horizon = 0.56;
    if (y < horizon) return distance(x, y, 0.5, horizon) < 0.17 ? sun : mix(top, bottom, y / horizon);
    const depth = (y - horizon) / (1 - horizon);
    const wave = Math.sin(y * 150 - depth * 40 + Math.sin(x * 9) * 1.5);
    const inReflection = Math.abs(x - 0.5) < 0.16 - depth * 0.05 + wave * 0.03;
    if (inReflection && wave > 0) return mix(sun, water, depth * 0.7);
    return wave > 0.93 ? foam : mix(water, mix(water, [0, 0, 0], 0.5), depth);
  });

/** Rows of buildings with lit windows. */
export const city = ({ top, bottom, building, light }) =>
  png(720, (x, y) => {
    const column = Math.floor(x * 9);
    const height = 0.3 + 0.16 * Math.abs(Math.sin(column * 2.3)) + 0.05 * (column % 3);
    const inBuilding = y > 1 - height - 0.2 && (x * 9) % 1 > 0.06;
    if (!inBuilding) return distance(x, y, 0.76, 0.17) < 0.07 ? light : mix(top, bottom, y * 1.3);
    const window = (x * 36) % 1 > 0.35 && (y * 26) % 1 > 0.4;
    const lit = Math.sin(Math.floor(x * 36) * 12.9 + Math.floor(y * 26) * 78.2) > 0.1;
    return window && lit ? light : mix(building, [0, 0, 0], (column % 3) * 0.14);
  });

/** A flat-lay of cups on a table. */
export const cups = ({ table, saucer, coffee }) =>
  png(720, (x, y) => {
    for (const [cx, cy, size] of [[0.35, 0.38, 1], [0.7, 0.68, 0.8]]) {
      const r = distance(x, y, cx, cy) / size;
      if (r < 0.13) return mix(coffee, [235, 205, 165], Math.sin(r * 90) > 0.4 ? 0.55 : 0);
      if (r < 0.16) return [250, 250, 248];
      if (r < 0.25) return r > 0.24 ? mix(saucer, [0, 0, 0], 0.12) : saucer;
      if (r < 0.265) return mix(table, [0, 0, 0], 0.25);
    }
    return mix(table, [0, 0, 0], 0.1 * Math.abs(Math.sin(y * 24 + Math.sin(x * 5))));
  });
