import { copyFile, mkdir } from 'node:fs/promises';
import { join } from 'node:path';
import sharp from 'sharp';

const [source, target] = process.argv.slice(2);
const menuMatte = new Set([61, 140, 195, 196, 211, 222, 246, 341, 342, 343]);
const sharedMatte = new Set([39, 41, 48, 78]);
for (let member = 21; member <= 37; member++) {
    sharedMatte.add(member);
    sharedMatte.add(member + 70);
}
const casts = [
    ['menu', menuMatte, [21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 39, 40, 46, 86, 89,
        181, 182, 183, 184, 186, 187, 191, 192, 207, 221, 223, 224, 225, 226, 227, 231,
        232, 233, 234, 235, 237, 241, 244, 245, 301, 302, 303, 331, 371, 372, 373]],
    ['levshr', sharedMatte, [1, 325]]
];
for (let number = 1; number <= 7; number++) {
    // Taksim's far backdrop uses Copy ink; both of its post sprites already have alpha.
    const matte = new Set(number === 7 ? [3] : [3, 7, 41, 42]);
    const plain = [112, 117, 161];
    if (number === 1) for (const arrow of [113, 114, 115]) matte.add(arrow);
    if (number === 7) plain.push(7, 41, 42);
    casts.push([`lev${number}`, matte, plain]);
}

function applyMatte(pixels, width, height) {
    const stack = [];
    function visit(x, y) {
        const index = y * width + x;
        const offset = index * 4;
        if (pixels[offset] === 255 && pixels[offset + 1] === 255
            && pixels[offset + 2] === 255 && pixels[offset + 3] > 0) {
            pixels.fill(0, offset, offset + 4);
            stack.push(index);
        }
    }
    for (let x = 0; x < width; x++) {
        visit(x, 0);
        visit(x, height - 1);
    }
    for (let y = 0; y < height; y++) {
        visit(0, y);
        visit(width - 1, y);
    }
    while (stack.length) {
        const index = stack.pop();
        const x = index % width;
        const y = Math.floor(index / width);
        if (x > 0) visit(x - 1, y);
        if (x + 1 < width) visit(x + 1, y);
        if (y > 0) visit(x, y - 1);
        if (y + 1 < height) visit(x, y + 1);
    }
}

for (const [cast, matte, plain] of casts) {
    await mkdir(join(target, cast), { recursive: true });
    for (const member of [...matte, ...plain]) {
        const name = `${member}.png`;
        const input = join(source, cast, name);
        const output = join(target, cast, name);
        if (!matte.has(member)) {
            await copyFile(input, output);
            continue;
        }
        const { data, info: { width, height } } = await sharp(input)
            .toColourspace('srgb').ensureAlpha().raw().toBuffer({ resolveWithObject: true });
        applyMatte(data, width, height);
        await sharp(data, { raw: { width, height, channels: 4 } }).png().toFile(output);
    }
}
