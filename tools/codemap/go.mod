// Pins codemap (https://github.com/rewindinity/codemap), the tool behind `make map`.
// It is a module of its own so it never mixes with the project's dependencies.
// Go downloads codemap's source at this version, verifies it against go.sum and compiles it.
// Update with `make map-tool-update`.
module github.com/rewindinity/Disvoke/tools/codemap

go 1.24

tool github.com/rewindinity/codemap/cmd/codemap

require (
	github.com/mattn/go-pointer v0.0.1 // indirect
	github.com/rewindinity/codemap v0.0.1 // indirect
	github.com/tree-sitter/go-tree-sitter v0.25.0 // indirect
	github.com/tree-sitter/tree-sitter-c v0.24.2 // indirect
	github.com/tree-sitter/tree-sitter-cpp v0.23.4 // indirect
	github.com/tree-sitter/tree-sitter-go v0.25.0 // indirect
	github.com/tree-sitter/tree-sitter-javascript v0.25.0 // indirect
	github.com/tree-sitter/tree-sitter-rust v0.24.2 // indirect
	github.com/tree-sitter/tree-sitter-typescript v0.23.2 // indirect
)
