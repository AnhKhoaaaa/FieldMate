"""Send the FCM "new data" message after each upload of index files to Hosting (contracts/README.md, "FCM push" section).

The message only has `data` (no `notification`): type = data_updated, field_id, date. Sent to topic `field-<field_id>`.
Uses the FCM HTTP v1 API with an access token from the service account key (ingest/firestore_fields.access_token)."""

from __future__ import annotations

from datetime import date
from pathlib import Path

SCOPE = "https://www.googleapis.com/auth/firebase.messaging"


def message(field_id: str, day: date) -> dict:
    return {
        "message": {
            "topic": f"field-{field_id}",
            "data": {"type": "data_updated", "field_id": field_id, "date": day.isoformat()},
        }
    }


def send(project: str, token: str, field_id: str, day: date, *, session=None) -> None:
    import requests

    s = session or requests.Session()
    r = s.post(
        f"https://fcm.googleapis.com/v1/projects/{project}/messages:send",
        json=message(field_id, day),
        headers={"Authorization": f"Bearer {token}"},
        timeout=30,
    )
    r.raise_for_status()


def fields_with_file(out: Path, day: date) -> list[str]:
    """Ids of the fields that have an index file for [day] in the Hosting upload folder."""
    return sorted(p.parent.name for p in out.glob(f"fields/*/{day.isoformat()}.json"))


def main(argv: list[str] | None = None) -> list[str]:
    """Message every field with a file for that day. Run AFTER the Hosting upload, so the app can download the new file."""
    import argparse
    import sys

    from ingest.firestore_fields import access_token

    ap = argparse.ArgumentParser(description="Gửi tin FCM data_updated sau khi đẩy file chỉ số lên Hosting")
    ap.add_argument("--key", type=Path, required=True, help="Khóa tài khoản dịch vụ Firebase (bí mật, ngoài repo)")
    ap.add_argument("--out", type=Path, required=True, help="Thư mục đã đẩy lên Hosting")
    ap.add_argument("--date", type=date.fromisoformat, required=True)
    ap.add_argument("--only", type=Path, default=None, help="File mã thửa (mỗi dòng một mã) do run_daily.py --report ghi: chỉ gửi cho các thửa này")
    a = ap.parse_args(argv)
    ids = fields_with_file(a.out, a.date)
    if a.only is not None:
        keep = {x.strip() for x in a.only.read_text(encoding="utf-8").splitlines() if x.strip()} if a.only.exists() else set()
        ids = [i for i in ids if i in keep]
    if ids:
        token, project = access_token(a.key, SCOPE)
        for fid in ids:
            send(project, token, fid, a.date)
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    print(f"Đã gửi tin cho {len(ids)} thửa, ngày {a.date}")
    return ids


if __name__ == "__main__":
    main()
