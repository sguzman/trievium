{lib, rustPlatform, pkg-config, makeWrapper, wayland, libxkbcommon, libGL,
 libx11, libxcursor, libxi, libxrandr, libxcb, wl-clipboard}:
rustPlatform.buildRustPackage {
  pname = "trievium";
  version = "1.1.0";
  src = lib.cleanSource ./.;
  cargoLock = {
    lockFile = ./Cargo.lock;
  };
  nativeBuildInputs = [pkg-config makeWrapper];
  buildInputs = [wayland libxkbcommon libGL libx11 libxcursor libxi libxrandr libxcb];
  postFixup = ''
    wrapProgram "$out/bin/trievium" \
      --prefix PATH : ${lib.makeBinPath [wl-clipboard]} \
      --prefix LD_LIBRARY_PATH : ${lib.makeLibraryPath [libGL wayland libxkbcommon]}
  '';
  meta = {
    description = "Keyboard-driven prefix-tree launcher";
    license = with lib.licenses; mit;
    mainProgram = "trievium";
    platforms = lib.platforms.linux;
  };
}
