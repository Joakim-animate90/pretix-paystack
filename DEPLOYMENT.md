# Deployment Guide for Pretix-Paystack Plugin

## Production Deployment

### 1. Install Plugin
```bash
# In your pretix environment
pip install pretix-paystack

# Or install from source
git clone https://github.com/MYHEAT-Choose-Life/pretix-paystack.git
cd pretix-paystack
pip install -e .
```

### 2. Configure Pretix Settings
Add to your pretix configuration:

```python
# settings.py
INSTALLED_APPS = [
    # ... other apps
    'pretix_paystack',
]

# Optional: Configure logging
LOGGING = {
    'loggers': {
        'pretix_paystack': {
            'handlers': ['file'],
            'level': 'INFO',
        },
    },
}
```

### 3. Run Migrations
```bash
python -m pretix migrate
```

### 4. Configure Paystack Dashboard

#### Get API Keys
1. Log into [Paystack Dashboard](https://dashboard.paystack.com)
2. Go to Settings → API Keys & Webhooks
3. Copy your Live/Test keys

#### Setup Webhook
1. In Paystack Dashboard: Settings → API Keys & Webhooks
2. Click "Create Webhook"
3. Set URL: `https://yourdomain.com/organizer/event/_paystack/webhook/`
4. Select events:
   - `charge.success`
   - `charge.failed`
   - `charge.dispute.create`
5. Save webhook secret

### 5. Configure Plugin in Pretix

#### Enable Plugin
1. Go to Event Settings → Plugins
2. Enable "Paystack" plugin

#### Configure Payment Settings
1. Go to Payment → Payment Methods
2. Click "Paystack"
3. Configure:

```
Endpoint: Live (for production)
Live Public Key: pk_live_xxxxx
Live Secret Key: sk_live_xxxxx
Webhook Secret: whsec_xxxxx

Supported Payment Channels:
☑ Credit/Debit Cards
☑ M-Pesa & Mobile Money
☑ Bank Transfer
☑ USSD
☐ QR Code (optional)

Default Payment Channel: (Leave empty for customer choice)
M-Pesa Shortcode: (Optional - your business shortcode)

Reconciliation Settings:
☑ Enable payment reconciliation
Reconciliation Interval: 10 minutes
Reconciliation Threshold: 10 minutes
```

## Testing in Production

### 1. Test Mode Setup
First test with sandbox credentials:

```
Endpoint: Sandbox
Sandbox Public Key: pk_test_xxxxx
Sandbox Secret Key: sk_test_xxxxx
```

### 2. Test Payment Flow
1. Create test event with KES currency (for M-Pesa)
2. Enable Paystack payment method
3. Test checkout with different payment methods:
   - Card: 4084084084084081
   - M-Pesa: 254708374149
   - Bank transfer: Any test details

### 3. Test Webhooks
```bash
# Test webhook endpoint
curl -X POST https://yourdomain.com/organizer/event/_paystack/webhook/ \
  -H "X-Paystack-Signature: test_signature" \
  -H "Content-Type: application/json" \
  -d '{"event":"charge.success","data":{"reference":"test"}}'
```

### 4. Test Reconciliation
```bash
# Manual reconciliation test
python manage.py paystack_reconcile --event=organizer/event-slug --dry-run
```

## Monitoring & Maintenance

### 1. Setup Monitoring
Monitor these metrics:
- Payment success rate
- Webhook delivery success
- Reconciliation job performance
- API response times

### 2. Log Monitoring
Key logs to monitor:
```
INFO: Payment confirmed via webhook
WARNING: Webhook signature verification failed  
ERROR: Payment reconciliation failed
INFO: Refund processed successfully
```

### 3. Periodic Tasks
Setup Celery beat for automatic reconciliation:

```python
# celery_beat_schedule
CELERY_BEAT_SCHEDULE = {
    'paystack-reconciliation': {
        'task': 'pretix_paystack.tasks.periodic_reconciliation',
        'schedule': crontab(minute='*/10'),  # Every 10 minutes
    },
    'paystack-cleanup': {
        'task': 'pretix_paystack.tasks.cleanup_old_payment_data',
        'schedule': crontab(hour=2, minute=0),  # Daily at 2 AM
    },
}
```

## Security Checklist

### ✅ API Keys
- [ ] Live keys stored securely (environment variables)
- [ ] Test keys separate from live keys
- [ ] Keys not logged or exposed in error messages

### ✅ Webhooks
- [ ] Webhook signature verification enabled
- [ ] HTTPS endpoint for webhooks
- [ ] Webhook secret stored securely

### ✅ Network Security
- [ ] HTTPS enforced for all payment pages
- [ ] Proper CORS configuration
- [ ] Rate limiting on webhook endpoints

## Performance Optimization

### 1. Database Optimization
```sql
-- Add indexes for better performance
CREATE INDEX idx_paystack_reference ON pretix_orderpayment 
USING gin((info::jsonb->'paystack_reference'));

CREATE INDEX idx_paystack_reconciliation ON pretix_orderpayment 
(created, state) WHERE provider = 'paystack';
```

### 2. Caching
```python
# Cache Paystack settings
CACHES = {
    'default': {
        'BACKEND': 'django_redis.cache.RedisCache',
        'LOCATION': 'redis://127.0.0.1:6379/1',
    }
}
```

### 3. Async Processing
Ensure Celery is configured for background tasks:
```bash
# Start Celery workers
celery -A pretix worker -l info

# Start Celery beat scheduler
celery -A pretix beat -l info
```

## Troubleshooting

### Common Issues

#### 1. M-Pesa Not Working
```bash
# Check currency is KES
# Verify M-Pesa enabled in Paystack account
# Ensure mobile_money in supported channels
```

#### 2. Webhooks Not Received
```bash
# Verify webhook URL is accessible
curl -I https://yourdomain.com/organizer/event/_paystack/webhook/

# Check webhook secret matches
# Verify events are selected in Paystack dashboard
```

#### 3. Payments Stuck in Pending
```bash
# Run manual reconciliation
python manage.py paystack_reconcile --event=org/event

# Check Paystack dashboard for payment status
# Verify reconciliation is enabled
```

#### 4. High API Error Rates
```bash
# Check API key validity
# Monitor rate limits
# Implement exponential backoff
```

### Debug Commands

```bash
# Check plugin status
python manage.py shell -c "
from pretix_paystack.payment import PaystackSettingsHolder
from pretix.base.models import Event
event = Event.objects.first()
provider = PaystackSettingsHolder(event)
print('Plugin loaded:', provider.identifier)
"

# Test webhook signature
python manage.py paystack_webhook_test --event=org/event

# Manual reconciliation with debug
python manage.py paystack_reconcile --event=org/event --force
```

## Backup & Recovery

### 1. Database Backup
```bash
# Backup payment data
pg_dump -t pretix_orderpayment pretix_db > payments_backup.sql
```

### 2. Configuration Backup
```bash
# Export plugin settings
python manage.py dumpdata pretix_paystack > paystack_config.json
```

### 3. Recovery Procedures
```bash
# Restore payment data
psql pretix_db < payments_backup.sql

# Restore configuration
python manage.py loaddata paystack_config.json
```

## Scaling Considerations

### High Volume Events
- Use Redis for caching payment states
- Implement connection pooling for database
- Scale Celery workers horizontally
- Monitor webhook processing latency

### Multi-Region Deployment
- Configure regional Paystack endpoints
- Implement geo-based payment routing
- Use CDN for static assets
- Monitor cross-region latency

## Compliance & Audit

### PCI Compliance
- Plugin doesn't store card data
- All payments processed via Paystack
- Secure transmission of payment references

### Audit Trail
- All payment state changes logged
- Webhook events stored with timestamps
- Reconciliation attempts tracked
- Refund operations logged

### Data Retention
```python
# Configure data retention policy
PAYSTACK_DATA_RETENTION_DAYS = 90  # Adjust as needed
```

This deployment guide ensures your pretix-paystack plugin with M-Pesa support is production-ready and secure!
