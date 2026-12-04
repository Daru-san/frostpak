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
  version = "0.4.0";
  __structuredAttrs = true;

  src = fetchFromGitHub {
    owner = "mariinkys";
    repo = "starrydex";
    tag = finalAttrs.version;
    hash = "sha256-ul2KY5NC+coC4jfCw8uZKy3tbHFSVoI0DgdileVkMb8=";
  };

  cargoHash = "sha256-DNzFFIZO6INi3heSbLEKguqn6CZUQQrC66EEK1giEdo=";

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
