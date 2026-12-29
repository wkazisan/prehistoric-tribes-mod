# Fix v4 build archive
PrehistoricTribes-fix-v4.zip split as base64 parts (connector is text-only).
Restore: cat PrehistoricTribes-fix-v4.zip.b64.part* | base64 -d > PrehistoricTribes-fix-v4.zip
