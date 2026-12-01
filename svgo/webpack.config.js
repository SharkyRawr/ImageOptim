"use strict";
const path = require("path");

module.exports = {
    cache: true,
    context: __dirname,
    entry: "./index.mjs",
    output: {
        path: path.join(__dirname, "build"),
        filename: "svgo.js",
    },
    target: "node",
    mode: "production",
    optimization: {
        minimize: true,
    },
};
