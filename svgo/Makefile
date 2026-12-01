all: ./build/svgo.js

./build/svgo.js: ./node_modules/.bin/webpack index.mjs webpack.config.js
	./node_modules/.bin/webpack

./node_modules/.bin/webpack: package.json package-lock.json
	npm ci && touch -c ./node_modules/.bin/webpack

clean:
	-rm -rf build node_modules

.PHONY: clean
