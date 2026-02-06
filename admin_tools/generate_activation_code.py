#!/usr/bin/env python3
"""
FuelMate Pro 360 - Activation Code Generator
Admin tool to generate activation codes for license activation.

Usage:
    python generate_activation_code.py --app-id FM360-XXXX-XXXX --ro-name "ABC Pump" --ro-code RO123 --duration 365

Requirements:
    pip install cryptography
"""

import argparse
import json
import base64
from datetime import datetime, timedelta
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import rsa, padding
from cryptography.hazmat.backends import default_backend


# RSA Private Key (PEM format) - KEEP THIS SECURE!
# This is a sample key - generate your own using:
# openssl genrsa -out private_key.pem 2048
# openssl rsa -in private_key.pem -pubout -out public_key.pem
PRIVATE_KEY_PEM = """-----BEGIN RSA PRIVATE KEY-----
MIIEpAIBAAKCAQEAw8vZ3qKq7VH0YqJ5xN2L8YvZ3qKq7VH0YqJ5xN2L8YvZ3qKq
7VH0YqJ5xN2L8YvZ3qKq7VH0YqJ5xN2L8YvZ3qKq7VH0YqJ5xN2L8YvZ3qKq7VH0
YqJ5xN2L8YvZ3qKq7VH0YqJ5xN2L8YvZ3qKq7VH0YqJ5xN2L8YvZ3qKq7VH0YqJ5
xN2L8YvZ3qKq7VH0YqJ5xN2L8YvZ3qKq7VH0YqJ5xN2L8YvZ3qKq7VH0YqJ5xN2L
8YvZ3qKq7VH0YqJ5xN2L8YvZ3qKq7VH0YqJ5xN2LIDaQAB...
-----END RSA PRIVATE KEY-----"""


def generate_activation_code(app_id: str, ro_name: str, ro_code: str, duration_days: int = 365) -> str:
    """
    Generate activation code for FuelMate Pro 360.
    
    Args:
        app_id: Unique App ID from user's device
        ro_name: Retail Outlet name
        ro_code: Retail Outlet code
        duration_days: License validity in days (default: 365)
    
    Returns:
        Activation code in format: BASE64(JSON).SIGNATURE
    """
    # Create payload
    issued_at = datetime.now()
    expires_at = issued_at + timedelta(days=duration_days)
    
    payload = {
        "app_id": app_id,
        "product": "FM-P-360",
        "issued_at": issued_at.isoformat(),
        "expires_at": expires_at.isoformat(),
        "ro_name": ro_name,
        "ro_code": ro_code,
    }
    
    # Convert to JSON and encode to Base64
    payload_json = json.dumps(payload, separators=(',', ':'))
    payload_base64 = base64.b64encode(payload_json.encode()).decode()
    
    # Load private key
    private_key = serialization.load_pem_private_key(
        PRIVATE_KEY_PEM.encode(),
        password=None,
        backend=default_backend()
    )
    
    # Sign the payload
    signature = private_key.sign(
        payload_base64.encode(),
        padding.PKCS1v15(),
        hashes.SHA256()
    )
    
    # Encode signature to Base64
    signature_base64 = base64.b64encode(signature).decode()
    
    # Combine payload and signature
    activation_code = f"{payload_base64}.{signature_base64}"
    
    return activation_code


def main():
    parser = argparse.ArgumentParser(
        description='Generate FuelMate Pro 360 activation codes'
    )
    parser.add_argument('--app-id', required=True, help='App ID from user device')
    parser.add_argument('--ro-name', required=True, help='Retail Outlet name')
    parser.add_argument('--ro-code', required=True, help='Retail Outlet code')
    parser.add_argument('--duration', type=int, default=365, help='License duration in days (default: 365)')
    
    args = parser.parse_args()
    
    # Generate activation code
    activation_code = generate_activation_code(
        app_id=args.app_id,
        ro_name=args.ro_name,
        ro_code=args.ro_code,
        duration_days=args.duration
    )
    
    print("\n" + "="*80)
    print("FUELMATE PRO 360 - ACTIVATION CODE GENERATED")
    print("="*80)
    print(f"\nApp ID:       {args.app_id}")
    print(f"RO Name:      {args.ro_name}")
    print(f"RO Code:      {args.ro_code}")
    print(f"Duration:     {args.duration} days")
    print(f"Expires:      {(datetime.now() + timedelta(days=args.duration)).strftime('%d-%m-%Y')}")
    print("\n" + "-"*80)
    print("ACTIVATION CODE:")
    print("-"*80)
    print(activation_code)
    print("="*80)
    print("\nShare this code with the user to activate their license.")
    print()


if __name__ == "__main__":
    main()
