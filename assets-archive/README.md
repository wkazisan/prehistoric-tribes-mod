# Binary archive (base64 parts)

GitHub connector push is UTF-8 only, so binary files (sprites, music, screenshots,
original files, final exe zip) are stored here as base64 parts of zip archives.
Restore: `cat binary-assets.zip.b64.part* | base64 -d > binary-assets.zip && unzip binary-assets.zip`
Same for `final-exe-zip.zip.b64.part*` -> PrehistoricTribes-final.zip -> PrehistoricTribes.exe.
Raw exe (105MB) exceeds GitHub 100MB/file limit; zip (40MB) is archived here and on Drive.

Style v2: `cat style-v2-assets.zip.b64.part* | base64 -d > style-v2-assets.zip && unzip style-v2-assets.zip` (new sprites, contact sheets, video frames). Exe zip on Drive: PrehistoricTribes-style-v2.zip

Fix v3: `cat fix-v3-exe-zip.zip.b64.part* | base64 -d > fix-v3.zip` -> PrehistoricTribes.exe. Screenshots: fix-v3-screenshots.zip.b64.

Fix v7: `cat fix-v7/PrehistoricTribes-fix-v7.zip.b64.part* | base64 -d > fix-v7.zip` -> PrehistoricTribes.exe. Also on Drive (Prehistoric Tribes folder).
