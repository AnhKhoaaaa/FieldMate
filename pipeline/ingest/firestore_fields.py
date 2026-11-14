"""Read the field files the app uploads to Cloud Firestore (`fields` collection; docs/kien-truc.md section 6).

Each device writes one document `fields/<uid>` per contracts/field.example.json, adding `owner_uid` and `updated_at`
(app/lib/platform/field_upload.dart). The pipeline reads with a service account key (bypassing Firestore rules),
calls the Firestore REST API, then writes each field as a field file that run_day.py reads with --field.

The exported field id is the document id (the device uid), so fields do not overwrite each other on Firebase Hosting.

The service account key is a secret (hard rule 7): keep it outside the repo and pass its path via --key or the
GOOGLE_APPLICATION_CREDENTIALS environment variable. The google-auth package (requirements.txt) exchanges the key for an access token.

Example (run inside pipeline/):
    .venv/bin/python -m ingest.firestore_fields --key ~/secrets/firebase-pipeline.json --out data/fields"""

from __future__ import annotations

import argparse
import json
import os
import sys
from pathlib import Path

FIRESTORE = "https://firestore.googleapis.com/v1"
SCOPE = "https://www.googleapis.com/auth/datastore"
COLLECTION = "fields"
SERVER_KEYS = ("owner_uid", "updated_at")


def decode_value(v: dict):
    """Convert one Firestore REST value (stringValue, mapValue…) into a Python value."""
    if "nullValue" in v:
        return None
    if "booleanValue" in v:
        return bool(v["booleanValue"])
    if "integerValue" in v:
        return int(v["integerValue"])
    if "doubleValue" in v:
        return float(v["doubleValue"])
    for k in ("stringValue", "timestampValue", "referenceValue"):
        if k in v:
            return v[k]
    if "mapValue" in v:
        return {k: decode_value(x) for k, x in (v["mapValue"].get("fields") or {}).items()}
    if "arrayValue" in v:
        return [decode_value(x) for x in (v["arrayValue"].get("values") or [])]
    if "geoPointValue" in v:
        return {"lat": v["geoPointValue"].get("latitude"), "lon": v["geoPointValue"].get("longitude")}
    raise ValueError(f"không đọc được giá trị Firestore: {list(v)}")


def doc_id(doc: dict) -> str:
    return doc["name"].rsplit("/", 1)[-1]


def to_field(doc: dict) -> dict | None:
    """Firestore document → field file per the contract. None when the field center is missing (the pipeline cannot compute)."""
    data = {k: decode_value(v) for k, v in (doc.get("fields") or {}).items()}
    c = data.get("centroid") or {}
    if not isinstance(c.get("lat"), (int, float)) or not isinstance(c.get("lon"), (int, float)):
        return None
    field = {k: v for k, v in data.items() if k not in SERVER_KEYS}
    field["field_id"] = doc_id(doc)
    return field


def list_documents(project: str, token: str, *, session=None, page_size: int = 100) -> list[dict]:
    """Every document in the `fields` collection, page by page."""
    import requests

    s = session or requests.Session()
    url = f"{FIRESTORE}/projects/{project}/databases/(default)/documents/{COLLECTION}"
    out, page = [], None
    while True:
        params = {"pageSize": page_size, **({"pageToken": page} if page else {})}
        r = s.get(url, params=params, headers={"Authorization": f"Bearer {token}"}, timeout=60)
        r.raise_for_status()
        body = r.json()
        out += body.get("documents", [])
        page = body.get("nextPageToken")
        if not page:
            return out


def access_token(key_path: Path, scope: str = SCOPE) -> tuple[str, str]:
    """Exchange the service account key for (access token, Firebase project id). [scope]: required scope, Firestore read by default."""
    from google.auth.transport.requests import Request
    from google.oauth2 import service_account

    creds = service_account.Credentials.from_service_account_file(str(key_path), scopes=[scope])
    creds.refresh(Request())
    project = json.loads(Path(key_path).read_text(encoding="utf-8"))["project_id"]
    return creds.token, project


def write_fields(docs: list[dict], out_dir: Path) -> list[Path]:
    """Write each field as out_dir/<field id>.json; skip documents without a field center. Delete files of fields that no longer exist."""
    out_dir.mkdir(parents=True, exist_ok=True)
    written = []
    for doc in docs:
        field = to_field(doc)
        if field is None:
            print(f"  BỎ QUA {doc_id(doc)}: thiếu tâm thửa", file=sys.stderr)
            continue
        p = out_dir / f"{field['field_id']}.json"
        p.write_text(json.dumps(field, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        written.append(p)
    keep = set(written)
    for old in out_dir.glob("*.json"):
        if old not in keep:
            old.unlink()
    return written


def main(argv: list[str] | None = None) -> list[Path]:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--key", type=Path, default=os.environ.get("GOOGLE_APPLICATION_CREDENTIALS"), help="Khóa tài khoản dịch vụ Firebase (bí mật, ngoài repo)")
    ap.add_argument("--out", type=Path, required=True, help="Thư mục ghi file thửa (không commit)")
    a = ap.parse_args(argv)
    if not a.key:
        ap.error("thiếu --key hoặc biến GOOGLE_APPLICATION_CREDENTIALS")
    token, project = access_token(Path(a.key))
    paths = write_fields(list_documents(project, token), a.out)
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    print(f"Đã ghi {len(paths)} thửa vào {a.out}")
    return paths


if __name__ == "__main__":
    main()
