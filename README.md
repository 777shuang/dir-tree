# Dir-tree Extension For Quarto

This filter adds formatting to directory tree text.

## Installing

```bash
quarto add 777shuang/dir-tree
```

This will install the extension under the `_extensions` subdirectory.
If you're using version control, you will want to check in this directory.

## Using

Wrap the BulletList in a Div and add the ".dir-tree" attribute.

```markdown
::: {.dir-tree}

- root
  - subdir1
    - subsubdir1
      - subsubsubdir1
  - subdir2
  - subdir3
    - subsubdir2
- root2
  - subdir2
:::
```
↓
```
root
├── subdir1
│   ├── subsubdir1
│   │   └── subsubsubdir1
│   ├── subdir2
│   └── subdir3
│       └── subsubdir2
└── root2
    └── subdir2
```

## Example

Here is the source code for a minimal example: [example.qmd](example.qmd).

