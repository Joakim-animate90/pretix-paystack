#!/bin/bash

# Create and activate virtual environment for testing
echo "Setting up test environment for pretix-paystack..."

# Create virtual environment
python3 -m venv venv
source venv/bin/activate

# Upgrade pip
pip install --upgrade pip

# Install test dependencies
pip install pytest pytest-django pytest-cov requests-mock

# Install pretix (you may need to adjust this based on your pretix installation)
# For development, you might want to install from source or use a specific version
pip install pretix

# Install the plugin in development mode
pip install -e .

echo "Test environment setup complete!"
echo ""
echo "To run tests:"
echo "1. Activate virtual environment: source venv/bin/activate"
echo "2. Run unit tests: pytest tests/test_main.py -v"
echo "3. Run integration tests: pytest tests/test_integration.py -v"
echo "4. Run all tests: pytest tests/ -v"
echo "5. Run with coverage: pytest tests/ --cov=pretix_paystack --cov-report=html"
echo ""
echo "To test specific features:"
echo "- Test webhook: python manage.py paystack_webhook_test --event=org/event"
echo "- Test reconciliation: python manage.py paystack_reconcile --event=org/event --dry-run"
