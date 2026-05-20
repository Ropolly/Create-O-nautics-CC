# bundle

A small standalone Lua bundler for ComputerCraft / CC:Tweaked projects.

It scans Lua files for static string-literal `require("...")` calls, resolves those modules from a root folder, and emits a single bundled Lua output file.

Bundled output includes:

- `-- BEGIN MODULE: ...` / `-- END MODULE: ...` markers
- `--# source: ...` hints for easier stack traces

## Install (uv)

From this repo:

```bash
uv tool install -e .
```

Or run without installing:

```bash
uv run bundle src/main.lua dist/main.lua
```

## Usage

```bash
bundle <entry> <output>
bundle <entry> <output> --root <root_dir>
bundle --project bundle.json
```

Example:

```bash
bundle src/main.lua dist/main.lua
```

### Project file (`bundle.json`)

```json
{
  "entry": "src/main.lua",
  "output": "dist/main.lua",
  "root": "src"
}
```

If `--root` / `root` is not provided, `bundle` will try to infer a suitable root by walking upward from the entry file's directory until it can resolve the entry file's direct `require()` calls.

## Notes

- Circular dependencies are handled by inserting a placeholder table into the module cache before running the module loader.
- Require scanning ignores `require(...)` inside comments and normal string literals.

## Tests

```bash
uv run python -m unittest discover -s tests -p "test_*.py"
```

## Example project

```
project/
  src/
    main.lua
    utils/
      math.lua
  dist/
```

## Current limitations

- Only supports string-literal requires like `require("foo")` / `require('foo.bar')`.
- Does not support dynamic requires like `require(module_name)`.
- Require scanning is not a full Lua parser.