{
  lib,
  rustPlatform,
  fetchFromGitHub,
  pkg-config,
  aws-lc,
  libxkbcommon,
  openssl,
  vulkan-loader,
  stdenv,
  wayland,
  just,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "starrydex";
  version = "0.4.1";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "mariinkys";
    repo = "starrydex";
    tag = finalAttrs.version;
    hash = "sha256-sSl81+dgenpvtB52MO73KUCwkyBZk2WXabYcTJCOZzs=";
  };

  cargoHash = "sha256-tglRSdwI99MFnN6mgV6pmsmch9RHoebOgpM8n3P3m4E=";

  nativeBuildInputs = [
    pkg-config
    just
  ];

  buildInputs = [
    aws-lc
    libxkbcommon
    openssl
    vulkan-loader
  ]
  ++ lib.optionals stdenv.hostPlatform.isLinux [
    wayland
  ];

  dontJustBuild = true;

  dontJustCheck = true;

  justFlags = [
    "--set"
    "prefix"
    (placeholder "out")
  ];

  postFixup = ''
    patchelf --add-rpath ${
      lib.makeLibraryPath [
        libxkbcommon
        vulkan-loader
        wayland
      ]
    } $out/bin/${finalAttrs.pname}
  '';

  passthru.updateArgs = [ ];

  meta = {
    description = "A Pokédex application for the COSMIC™ desktop";
    homepage = "https://github.com/mariinkys/starrydex";
    changelog = "https://github.com/mariinkys/starrydex/releases/tag/${finalAttrs.src.tag}";
    license = lib.licenses.gpl3Only;
    maintainers = with lib.maintainers; [ daru-san ];
    mainProgram = "starrydex";
  };
})
