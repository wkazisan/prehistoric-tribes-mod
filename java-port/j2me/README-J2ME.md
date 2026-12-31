# J2ME build (fixed dexing)
Compile JDK8: javac -source 1.4 -target 1.4 (class major 48), jar with manifest.mf.
Verified: Android d8 dexes PrehistoricTribes-J2ME.jar exit 0 (MIDP type warnings only, provided by J2ME Loader).
Jar stored as base64 chunks in jar-base64/ (connector text-only): cat part-* | base64 -d > PrehistoricTribes-J2ME.jar
Desktop jar similarly in ../jar-base64/.
Private personal use only. No Polish txt / token files included.
