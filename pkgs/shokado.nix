{
  lib,
  stdenv,
  fetchFromGitHub,
  nix-update-script,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "shokado";
  version = "0.1.0-alpha";
  __structuredAttrs = true;
  strictDeps = true;

  src = fetchFromGitHub {
    owner = "shokado";
    repo = "shokado";
    tag = finalAttrs.version;
    hash = "sha256-IxhxzMkg2C14SkWewXKm2UJGTkAOFkrQe2LqRiq/nuk=";
  };

  passthru.updateScript = nix-update-script { };

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/lib $out/include
    find .build/debug/bin -maxdepth 1 -type f -exec install -m 755 {} $out/bin/ \;
    cp .build/debug/lib/*.a $out/lib/
    cp .build/debug/std.sbc $out/lib/
    cp src/lib/shokado/*.h $out/include/
    cp src/lib/bento/*.h $out/include/

    runHook postInstall
  '';

  meta = {
    description = "Shader compiler infrastructure for building shaders and shader tools";
    homepage = "https://github.com/shokado/shokado";
    changelog = "https://github.com/shokado/shokado/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.unfree; # FIXME: nix-init did not find a license
    maintainers = with lib.maintainers; [ iogamaster ];
    mainProgram = "shokado";
    platforms = lib.platforms.all;
  };
})
