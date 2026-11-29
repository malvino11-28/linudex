#!/usr/bin/env python3
import os
import sys
import json
import hmac
import hashlib
import secrets
import getpass
import tempfile
import time
import math
from pathlib import Path

CONFIG_DIR = Path.home() / ".config/linudex"
CONFIG_FILE = CONFIG_DIR / "lockscreen.json"
SCRYPT_N = 32768
SCRYPT_R = 8
SCRYPT_P = 3

def derive_key(password, salt):
    return hashlib.scrypt(password.encode("utf-8"), salt=salt,
                          n=SCRYPT_N, r=SCRYPT_R, p=SCRYPT_P,
                          maxmem=64 * 1024 * 1024, dklen=32)

def setup_password():
    if CONFIG_FILE.exists():
        print("A password is already configured.")
        return False
    password = getpass.getpass("New password: ")
    confirmation = getpass.getpass("Confirm password: ")
    if len(password) < 6:
        print("The password must contain at least 6 characters.")
        return False
    if password != confirmation:
        print("Passwords do not match.")
        return False
    salt = secrets.token_bytes(32)
    key = derive_key(password, salt)
    data = {"version": 1, "algorithm": "scrypt",
            "salt": salt.hex(), "hash": key.hex()}
    CONFIG_DIR.mkdir(mode=0o700, parents=True, exist_ok=True)
    fd = os.open(CONFIG_FILE, os.O_WRONLY | os.O_CREAT | os.O_EXCL, 0o600)
    with os.fdopen(fd, "w") as file:
        json.dump(data, file, indent=4)
    print("Password configured successfully.")
    return True

def verify_password(password):
    try:
        with CONFIG_FILE.open("r") as file:
            data = json.load(file)
        if data["version"] != 1 or data["algorithm"] != "scrypt":
            return False
        salt = bytes.fromhex(data["salt"])
        expected_key = bytes.fromhex(data["hash"])
        if len(salt) != 32 or len(expected_key) != 32:
            return False
        return hmac.compare_digest(derive_key(password, salt), expected_key)
    except (OSError, ValueError, KeyError, TypeError):
        return False

def update_password(password):
    salt = secrets.token_bytes(32)
    data = {"version": 1, "algorithm": "scrypt",
            "salt": salt.hex(), "hash": derive_key(password, salt).hex()}
    fd, temp_path = tempfile.mkstemp(dir=CONFIG_DIR, prefix=".lockscreen-", suffix=".tmp")
    try:
        with os.fdopen(fd, "w") as file:
            json.dump(data, file, indent=4)
            file.flush()
            os.fsync(file.fileno())
        os.replace(temp_path, CONFIG_FILE)
    finally:
        if os.path.exists(temp_path):
            os.unlink(temp_path)

def change_password():
    if not CONFIG_FILE.is_file():
        print("No password configured.")
        return False
    current_password = getpass.getpass("Current password: ")
    if not verify_password(current_password):
        print("Incorrect current password.")
        return False
    new_password = getpass.getpass("New password: ")
    confirmation = getpass.getpass("Confirm new password: ")
    if len(new_password) < 6:
        print("The password must contain at least 6 characters.")
        return False
    if new_password != confirmation:
        print("Passwords do not match.")
        return False
    if new_password == current_password:
        print("The new password must differ from the current password.")
        return False
    try:
        update_password(new_password)
    except (OSError, ValueError) as error:
        print(f"Failed to update password: {error}")
        return False
    print("Password changed successfully.")
    return True

def reset_password():
    if not sys.stdin.isatty():
        print("Recovery requires an interactive terminal.")
        return False
    if os.environ.get("DISPLAY") or os.environ.get("WAYLAND_DISPLAY"):
        print("Run recovery from native Termux.")
        return False
    if not CONFIG_FILE.is_file():
        print("No password configured. Use --setup.")
        return False
    print("=== LinuDex Password Recovery ===")
    print("\nThe current credential will be replaced.")
    print("The previous password will no longer work.\n")
    if input("Type RESET to continue: ") != "RESET":
        print("Operation cancelled.")
        return False
    password = getpass.getpass("New password: ")
    confirmation = getpass.getpass("Confirm new password: ")
    if len(password) < 6:
        print("The password must contain at least 6 characters.")
        return False
    if password != confirmation:
        print("Passwords do not match.")
        return False
    try:
        update_password(password)
    except (OSError, ValueError) as error:
        print(f"Failed to reset password: {error}")
        return False
    print("Password reset successfully.")
    return True

class AttemptLimiter:
    FREE_ATTEMPTS = 2
    INITIAL_DELAY = 2
    MAX_DELAY = 30

    def __init__(self):
        self.failed_attempts = 0
        self.blocked_until = 0.0

    def remaining_seconds(self):
        return max(0, math.ceil(self.blocked_until - time.monotonic()))

    def is_blocked(self):
        return self.remaining_seconds() > 0

    def register_failure(self):
        self.failed_attempts += 1
        if self.failed_attempts <= self.FREE_ATTEMPTS:
            return 0
        exponent = min(self.failed_attempts - self.FREE_ATTEMPTS - 1, 4)
        delay = min(self.INITIAL_DELAY * (2 ** exponent), self.MAX_DELAY)
        self.blocked_until = time.monotonic() + delay
        return delay

    def reset(self):
        self.failed_attempts = 0
        self.blocked_until = 0.0

    def authenticate(self, password):
        if self.is_blocked():
            return "blocked"
        if verify_password(password):
            self.reset()
            return "success"
        self.register_failure()
        return "invalid"

if __name__ == "__main__":
    if "--setup" in sys.argv:
        sys.exit(0 if setup_password() else 1)
    elif "--test" in sys.argv:
        password = getpass.getpass("Password: ")
        if verify_password(password):
            print("Authentication successful.")
            sys.exit(0)
        print("Authentication failed.")
        sys.exit(1)
    elif "--change" in sys.argv:
        sys.exit(0 if change_password() else 1)
    elif "--reset" in sys.argv:
        sys.exit(0 if reset_password() else 1)
    else:
        print("Options: --setup, --test, --change, --reset")
        sys.exit(1)
