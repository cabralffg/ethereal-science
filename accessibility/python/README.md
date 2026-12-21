# Python palette diagnostics

From the repository root:

```bash
python -m pip install -r examples/python/requirements.txt
python accessibility/python/test_palettes.py
```

The script analyses all JSON palettes and writes a CSV plus swatch sheets to `accessibility/reports/`. CVD simulation requires `colorspacious`; without it, CVD columns are omitted and the report explicitly notes that simulations were not run.
