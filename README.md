# gopurs-js-bigints

Go adaptation of the `JS.BigInt` PureScript module. The public types and
operations are in `src/JS/BigInt.purs`; `src/JS/BigInt.go` supplies the Go FFI
and `src/JS/BigInt.js` the JavaScript FFI.

## Local Go development

Follow the [local Go development guide](../gopurs/README.md#develop-one-library-locally)
for toolchain setup, sibling dependencies, Spago configuration (`spago.yaml`)
and Go commands. Tests enter through `test/Main.purs` (`Test.Main`):

```sh
./bin/test
./bin/test --dev
```

See [LICENSE](LICENSE) and [NOTICE.md](NOTICE.md) for license and provenance
details.
