# PyPI Deployment Guide

## Prerequisites

### 1. Install Build Tools
```bash
pip install --upgrade pip build twine
```

### 2. Create PyPI Account
1. Register at [PyPI](https://pypi.org/account/register/)
2. Verify email address
3. Enable 2FA (recommended)

### 3. Create API Token
1. Go to [PyPI Account Settings](https://pypi.org/manage/account/)
2. Create API token with scope for this project
3. Save token securely

## Build Package

### 1. Clean Previous Builds
```bash
rm -rf dist/ build/ *.egg-info/
```

### 2. Build Distribution
```bash
python -m build
```

This creates:
- `dist/pretix_paystack-1.0.0-py3-none-any.whl` (wheel)
- `dist/pretix-paystack-1.0.0.tar.gz` (source)

### 3. Verify Package
```bash
twine check dist/*
```

## Test Upload (TestPyPI)

### 1. Upload to TestPyPI
```bash
twine upload --repository testpypi dist/*
```

### 2. Test Installation
```bash
pip install --index-url https://test.pypi.org/simple/ pretix-paystack
```

## Production Upload

### 1. Upload to PyPI
```bash
twine upload dist/*
```

### 2. Verify Upload
Visit: https://pypi.org/project/pretix-paystack/

## Automated Deployment with GitHub Actions

Add to `.github/workflows/publish.yml`:

```yaml
name: Publish to PyPI

on:
  release:
    types: [published]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
    - uses: actions/checkout@v4
    - name: Set up Python
      uses: actions/setup-python@v4
      with:
        python-version: '3.10'
    
    - name: Install dependencies
      run: |
        python -m pip install --upgrade pip
        pip install build twine
    
    - name: Build package
      run: python -m build
    
    - name: Publish to PyPI
      env:
        TWINE_USERNAME: __token__
        TWINE_PASSWORD: ${{ secrets.PYPI_API_TOKEN }}
      run: twine upload dist/*
```

## Version Management

### Update Version
Edit `pretix_paystack/__init__.py`:
```python
__version__ = "1.0.1"
```

### Create Git Tag
```bash
git tag v1.0.1
git push origin v1.0.1
```

## Installation Commands

After deployment, users can install with:

```bash
# Latest version
pip install pretix-paystack

# Specific version
pip install pretix-paystack==1.0.0

# With extras (if defined)
pip install pretix-paystack[dev]
```

## Package Information

- **Package Name**: `pretix-paystack`
- **Import Name**: `pretix_paystack`
- **PyPI URL**: https://pypi.org/project/pretix-paystack/
- **Documentation**: https://github.com/MYHEAT-Choose-Life/pretix-paystack

## Troubleshooting

### Common Issues

1. **Build Fails**
   ```bash
   # Check pyproject.toml syntax
   python -c "import tomli; tomli.load(open('pyproject.toml', 'rb'))"
   ```

2. **Upload Fails**
   ```bash
   # Check credentials
   twine upload --verbose dist/*
   ```

3. **Version Conflicts**
   ```bash
   # Increment version number
   # Delete old dist files
   rm -rf dist/
   ```

### Security Best Practices

- Use API tokens, not passwords
- Store tokens in GitHub Secrets
- Enable 2FA on PyPI account
- Regularly rotate API tokens
- Use trusted publishers when possible
