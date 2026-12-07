import requests
import plistlib
from getpass import getpass
from pathlib import Path

config_path = Path(__file__).with_name(
    "GoogleService-Info.plist"
)

with open(config_path, "rb") as file:
    config = plistlib.load(file)

api_key = config["API_KEY"]
project_id = config["PROJECT_ID"]

email = input("Enter Firebase Email: ")
password = getpass("Enter Firebase Password: ")

auth_url = (
    "https://identitytoolkit.googleapis.com/v1/"
    f"accounts:signInWithPassword?key={api_key}"
)

response = requests.post(
    auth_url,
    json={
        "email": email,
        "password": password,
        "returnSecureToken": True
    },
    timeout=30
)

if response.status_code != 200:
    print("Login Failed:", response.json()["error"]["message"])
    exit()

user = response.json()
uid = user["localId"]
token = user["idToken"]

print("Firebase Login Successful")
print("User UID:", uid)

db_url = (
    "https://firestore.googleapis.com/v1/"
    f"projects/{project_id}/databases/(default)/"
    f"documents/users/{uid}/gears"
)

headers = {
    "Authorization": f"Bearer {token}"
}

gear = {
    "fields": {
        "gearName": {"stringValue": "Sony A7 III"},
        "category": {"stringValue": "Camera Bodies"},
        "brand": {"stringValue": "Sony"},
        "location": {"stringValue": "Camera Bag 1"},
        "status": {"stringValue": "Ready"}
    }
}

response = requests.post(
    db_url,
    headers=headers,
    json=gear,
    timeout=30
)

if response.status_code == 200:
    print("Gear Added Successfully")
    print("Firestore Database Connected")
else:
    print("Database Error:", response.json())