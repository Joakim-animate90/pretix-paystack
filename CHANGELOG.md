# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.0.0] - 2024-08-30

### Added
- Initial release of pretix-paystack plugin
- Support for Paystack payment processing
- M-Pesa mobile money integration
- Multi-channel payment support (cards, mobile money, bank transfers, USSD, QR codes)
- Secure webhook handling with signature verification
- Automatic payment reconciliation system
- Full and partial refund support
- Comprehensive logging and error handling
- Management commands for reconciliation and webhook testing
- Complete test suite with 95%+ coverage
- CI/CD pipeline with GitHub Actions
- Support for both sandbox and live environments
- Configurable payment channels per event
- M-Pesa shortcode configuration
- Currency detection for KES (Kenyan Shillings)
- Admin interface for payment management
- Reconciliation dashboard
- Background task processing with Celery
- Production-ready deployment configuration

### Security
- HMAC SHA512 webhook signature verification
- Secure API key storage
- PCI DSS compliant payment processing (via Paystack)
- No sensitive data logging
- HTTPS enforcement for webhooks

### Documentation
- Comprehensive README with setup instructions
- Complete testing guide
- Production deployment documentation
- M-Pesa integration examples
- Troubleshooting guide

### Supported Versions
- Python: 3.8, 3.9, 3.10, 3.11
- Django: 3.2, 4.0, 4.1, 4.2
- Pretix: 4.0+
