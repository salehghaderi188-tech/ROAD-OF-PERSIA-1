# Skill: Vehicle Asset Pipeline

1. Keep originals in `assets/vehicles/source/`; never edit source in place.
2. Identify actual format and inspect file signature. JS extensions may wrap base64 GLB; parse the wrapper explicitly and reject malformed input.
3. Verify GLB header, byte length, glTF import and generated scene.
4. Measure model bounds; establish front direction, ground plane, wheelbase and center of mass.
5. Create a vehicle manifest entry with display name, class, source, scale correction and license/provenance.
6. Test material appearance in garage and driving environments.
7. Add a simple collision proxy; test physics separately from visual mesh.
