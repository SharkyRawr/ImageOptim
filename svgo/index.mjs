import { optimize } from 'svgo/browser';
import fs from 'node:fs';

const defaults = [
    'cleanupAttrs',
    'cleanupNumericValues',
    'convertColors',
    'convertStyleToAttrs',
    'minifyStyles',
    'moveGroupAttrsToElems',
    'removeComments',
    'removeDoctype',
    'removeEditorsNSData',
    'removeEmptyAttrs',
    'removeEmptyContainers',
    'removeEmptyText',
    'removeNonInheritableGroupAttrs',
    'removeXMLProcInst',
];

const lossy = [
    'cleanupIds',
    'collapseGroups',
    'convertPathData',
    'convertShapeToPath',
    'convertTransform',
    'mergePaths',
    'moveElemsAttrsToGroup',
    'removeDesc',
    'removeHiddenElems',
    'removeMetadata',
    'removeTitle',
    'removeUnknownsAndDefaults',
    'removeUnusedNS',
    'removeUselessDefs',
    'removeUselessStrokeAndFill',
    'removeViewBox',
];


try {
    const useLossy = process.argv[2];
    const inFile = process.argv[3];
    const outFile = process.argv[4];
    const svg = fs.readFileSync(inFile, 'utf8');
    const plugins = useLossy === '1' ? defaults.concat(lossy) : defaults;
    const result = optimize(svg, { plugins });
    fs.writeFileSync(outFile, result.data);
} catch(err) {
    console.error(err);
    process.exit(1);
}
