# FuelMate Pro 360 - Admin Tools

This directory contains administrative tools for managing FuelMate Pro 360 licenses.

## Activation Code Generator

### Prerequisites

```bash
pip install cryptography
```

### Usage

```bash
python generate_activation_code.py \
  --app-id "FM360-XXXX-XXXX-XXXX" \
  --ro-name "ABC Filling Station" \
  --ro-code "RO12345" \
  --duration 365
```

### Parameters

- `--app-id`: Unique App ID received from user (via WhatsApp)
- `--ro-name`: Retail Outlet name
- `--ro-code`: Retail Outlet code
- `--duration`: License validity in days (default: 365)

### Workflow

1. **User completes payment** → Razorpay payment ID generated
2. **App auto-sends WhatsApp message** to admin with:
   - App ID
   - RO Name
   - RO Code
   - Payment ID
3. **Admin verifies payment** in Razorpay dashboard
4. **Admin runs this script** with App ID and RO details
5. **Script generates activation code** (Base64 + RSA signature)
6. **Admin sends code to user** (WhatsApp/Email)
7. **User pastes code in app** → License activated

### Security Notes

- **Private Key**: Keep `PRIVATE_KEY_PEM` secure. Never share it.
- **Public Key**: Embedded in Flutter app for verification.
- **Generate Keys**: Use OpenSSL to generate your own key pair:
  ```bash
  openssl genrsa -out private_key.pem 2048
  openssl rsa -in private_key.pem -pubout -out public_key.pem
  ```
- Replace the sample keys in both `generate_activation_code.py` and `activation_code_validator.dart`.

### Example Output

```
================================================================================
FUELMATE PRO 360 - ACTIVATION CODE GENERATED
================================================================================

App ID:       FM360-a1b2c3d4-e5f6-7890-abcd-ef1234567890
RO Name:      ABC Filling Station
RO Code:      RO12345
Duration:     365 days
Expires:      25-01-2027

--------------------------------------------------------------------------------
ACTIVATION CODE:
--------------------------------------------------------------------------------
eyJhcHBfaWQiOiJGTTM2MC1hMWIyYzNkNC1lNWY2LTc4OTAtYWJjZC1lZjEyMzQ1Njc4OTAiLCJwcm9kdWN0IjoiRk0tUC0zNjAiLCJpc3N1ZWRfYXQiOiIyMDI2LTAxLTI1VDE3OjQ5OjUyKzA1OjMwIiwiZXhwaXJlc19hdCI6IjIwMjctMDEtMjVUMTc6NDk6NTIrMDU6MzAiLCJyb19uYW1lIjoiQUJDIEZpbGxpbmcgU3RhdGlvbiIsInJvX2NvZGUiOiJSTzEyMzQ1In0=.aGVsbG93b3JsZHNpZ25hdHVyZQ==
================================================================================

Share this code with the user to activate their license.
```
