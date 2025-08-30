# Testing Guide for Pretix-Paystack Plugin

## Quick Start Testing

### 1. Setup Virtual Environment
```bash
# Create and activate virtual environment
python3 -m venv venv
source venv/bin/activate

# Install dependencies
pip install --upgrade pip
pip install pytest pytest-django pytest-cov requests-mock django
pip install -e .
```

### 2. Run Core Tests
```bash
# Run standalone tests (no pretix required)
pytest tests/test_standalone.py -v

# Run with coverage
pytest tests/test_standalone.py --cov=pretix_paystack --cov-report=html

# Run specific test
pytest tests/test_standalone.py::TestPaystackCore::test_currency_detection_for_mpesa -v
```

## Testing Levels

### Level 1: Core Logic Tests (✅ Working)
**File:** `tests/test_standalone.py`
**Purpose:** Test core Paystack functionality without Django/Pretix dependencies

```bash
pytest tests/test_standalone.py -v
```

**Tests:**
- ✅ Webhook signature verification
- ✅ M-Pesa API payload generation  
- ✅ Payment channel configuration
- ✅ Currency detection for M-Pesa
- ✅ Test credentials validation

### Level 2: Integration Tests (Requires Pretix)
**File:** `tests/test_integration.py`
**Purpose:** Test with real/mocked Paystack API calls

```bash
# With real Paystack sandbox API (requires keys)
PAYSTACK_TEST_PUBLIC_KEY=pk_test_xxx \
PAYSTACK_TEST_SECRET_KEY=sk_test_xxx \
PAYSTACK_TEST_WEBHOOK_SECRET=whsec_xxx \
pytest tests/test_integration.py -v

# With mocked API calls (no keys needed)
pytest tests/test_integration.py::test_mocked_payment_flow -v
```

### Level 3: Full Django Tests (Requires Full Pretix Setup)
**File:** `tests/test_main.py`
**Purpose:** Test with full Django/Pretix environment

```bash
# Requires pretix installation
pip install pretix
pytest tests/test_main.py -v
```

## Manual Testing

### 1. Test Webhook Integration
```bash
# Test webhook endpoint
python manage.py paystack_webhook_test --event=organizer/event-slug

# Test with specific event type
python manage.py paystack_webhook_test \
  --event=organizer/event-slug \
  --test-event=charge.success \
  --reference=test-mpesa-123
```

### 2. Test Payment Reconciliation
```bash
# Dry run (shows what would be reconciled)
python manage.py paystack_reconcile --event=organizer/event-slug --dry-run

# Actual reconciliation
python manage.py paystack_reconcile --event=organizer/event-slug

# Force reconciliation even if disabled
python manage.py paystack_reconcile --event=organizer/event-slug --force
```

### 3. Test Specific Payment Methods

#### M-Pesa Testing
```bash
# Test M-Pesa webhook
curl -X POST http://localhost:8000/organizer/event/_paystack/webhook/ \
  -H "X-Paystack-Signature: $(echo -n '{"event":"charge.success","data":{"reference":"test","channel":"mobile_money"}}' | openssl dgst -sha512 -hmac 'your_webhook_secret')" \
  -H "Content-Type: application/json" \
  -d '{"event":"charge.success","data":{"reference":"test","channel":"mobile_money","mobile_money":{"provider":"mpesa","phone":"254708374149"}}}'
```

#### Card Testing
```bash
# Test card webhook
curl -X POST http://localhost:8000/organizer/event/_paystack/webhook/ \
  -H "X-Paystack-Signature: $(echo -n '{"event":"charge.success","data":{"reference":"test","channel":"card"}}' | openssl dgst -sha512 -hmac 'your_webhook_secret')" \
  -H "Content-Type: application/json" \
  -d '{"event":"charge.success","data":{"reference":"test","channel":"card","authorization":{"last4":"4081"}}}'
```

## Test Credentials

### Paystack Sandbox Credentials
```bash
# Test API Keys (get from Paystack dashboard)
PAYSTACK_TEST_PUBLIC_KEY=pk_test_xxxxxxxxxx
PAYSTACK_TEST_SECRET_KEY=sk_test_xxxxxxxxxx
PAYSTACK_TEST_WEBHOOK_SECRET=whsec_xxxxxxxxxx
```

### Test Payment Details
```bash
# Card Testing
Card Number: 4084084084084081
Expiry: 12/25
CVV: 123
PIN: 1234

# M-Pesa Testing
Phone: 254708374149
Currency: KES (Kenyan Shillings)

# Bank Transfer Testing
Any test account details work in sandbox mode
```

## Continuous Integration Testing

### GitHub Actions (Automated)
The CI workflow runs automatically on push/PR:
```bash
# Triggers on:
- push to main/develop
- pull requests to main/develop

# Test matrix:
- Python: 3.8, 3.9, 3.10, 3.11
- Django: 3.2, 4.0, 4.1, 4.2
```

### Local CI Simulation
```bash
# Run the same tests as CI
pytest tests/ --cov=pretix_paystack --cov-report=xml
black --check pretix_paystack/ tests/
flake8 pretix_paystack/ tests/
isort --check-only pretix_paystack/ tests/
```

## Performance Testing

### Load Testing Webhooks
```bash
# Install Apache Bench
sudo apt-get install apache2-utils

# Test webhook endpoint
ab -n 100 -c 10 -T application/json -p webhook_payload.json \
  http://localhost:8000/organizer/event/_paystack/webhook/
```

### Memory Usage Testing
```bash
# Install memory profiler
pip install memory-profiler

# Profile reconciliation task
python -m memory_profiler manage.py paystack_reconcile --event=org/event
```

## Security Testing

### Webhook Security
```bash
# Test invalid signatures (should fail)
curl -X POST http://localhost:8000/organizer/event/_paystack/webhook/ \
  -H "X-Paystack-Signature: invalid_signature" \
  -H "Content-Type: application/json" \
  -d '{"event":"charge.success","data":{"reference":"test"}}'

# Test missing signatures (should fail)
curl -X POST http://localhost:8000/organizer/event/_paystack/webhook/ \
  -H "Content-Type: application/json" \
  -d '{"event":"charge.success","data":{"reference":"test"}}'
```

### API Key Security
```bash
# Test with invalid API keys (should fail gracefully)
PAYSTACK_TEST_SECRET_KEY=sk_test_invalid \
pytest tests/test_integration.py::test_real_payment_initialization -v
```

## Debugging Tests

### Enable Debug Logging
```python
# Add to test settings
LOGGING = {
    'version': 1,
    'handlers': {
        'console': {'class': 'logging.StreamHandler'},
    },
    'loggers': {
        'pretix_paystack': {
            'handlers': ['console'],
            'level': 'DEBUG',
        },
    },
}
```

### Run Tests with Debug Output
```bash
# Verbose output with logging
pytest tests/test_standalone.py -v -s --log-cli-level=DEBUG

# Stop on first failure
pytest tests/test_standalone.py -x

# Run specific test with pdb debugger
pytest tests/test_standalone.py::test_mpesa_detection -v --pdb
```

## Test Coverage Analysis

### Generate Coverage Report
```bash
# HTML coverage report
pytest tests/ --cov=pretix_paystack --cov-report=html
open htmlcov/index.html

# Terminal coverage report
pytest tests/ --cov=pretix_paystack --cov-report=term-missing

# XML coverage for CI
pytest tests/ --cov=pretix_paystack --cov-report=xml
```

### Coverage Targets
- **Core Logic:** >95% coverage
- **API Integration:** >90% coverage  
- **Error Handling:** >85% coverage
- **Overall:** >90% coverage

## Test Data Management

### Create Test Fixtures
```python
# tests/fixtures.py
import pytest
from decimal import Decimal

@pytest.fixture
def mpesa_payment_data():
    return {
        'email': 'test@example.com',
        'amount': Decimal('100.00'),
        'currency': 'KES',
        'channel': 'mobile_money',
        'phone': '254708374149'
    }
```

### Use Test Database
```python
# tests/conftest.py
import pytest
from django.test import override_settings

@pytest.fixture(scope='session')
def django_db_setup():
    settings.DATABASES['default'] = {
        'ENGINE': 'django.db.backends.sqlite3',
        'NAME': ':memory:'
    }
```

## Troubleshooting Tests

### Common Issues

1. **Import Errors**
   ```bash
   # Install missing dependencies
   pip install -e .
   ```

2. **Database Errors**
   ```bash
   # Use in-memory database for tests
   export DATABASE_URL=sqlite://:memory:
   ```

3. **API Rate Limits**
   ```bash
   # Use mocked tests instead of real API calls
   pytest tests/test_standalone.py -v
   ```

4. **Webhook Signature Failures**
   ```bash
   # Verify webhook secret matches
   echo -n 'payload' | openssl dgst -sha512 -hmac 'secret'
   ```

## Test Automation

### Pre-commit Hooks
```bash
# Install pre-commit
pip install pre-commit

# Setup hooks
pre-commit install

# Run manually
pre-commit run --all-files
```

### Test Scripts
```bash
# Create test runner script
cat > run_tests.sh << 'EOF'
#!/bin/bash
set -e
source venv/bin/activate
pytest tests/test_standalone.py -v
echo "✅ All tests passed!"
EOF

chmod +x run_tests.sh
./run_tests.sh
```

This comprehensive testing guide ensures your pretix-paystack plugin with M-Pesa support is thoroughly tested and production-ready!
