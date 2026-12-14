#!/usr/bin/env python3
"""Build the TdmUpdate Android plugin and inject it into an exported APK.

Child DU (13 Dec 2026). Godot 4.3 v2 Android plugins normally need the
Gradle build; Gradle's daemon does not run reliably in this VM, so this
script does the equivalent steps directly:

  1. javac android_plugin/src/.../TdmUpdatePlugin.java against
     android.jar + Godot's godot-lib classes.jar (from the installed
     4.3 export template's android_source.zip).
  2. d8 -> classes dex (min-api 21, matching the APK).
  3. Add the dex to the APK as the next classesN.dex.
  4. Edit the binary AndroidManifest.xml: add
       <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
       <meta-data android:name="org.godotengine.plugin.v2.TdmUpdate"
                  android:value="com.tdmarena.update.TdmUpdatePlugin"/>
     (GodotPluginRegistry discovers plugins by that meta-data prefix --
     verified in the 4.3 godot-lib classes.jar.)
  5. zipalign + apksigner sign with the SAME debug keystore the export
     used (tools/debug.keystore), then apksigner verify.

Usage:
  python3 project/tools_src/inject_update_plugin.py builds/TDM-Arena.apk
      [--out builds/TDM-Arena-plugin.apk] [--dex-only]

Never uploads/commits. Idempotent: refuses if the plugin meta-data is
already present.
"""
import os
import shutil
import struct
import subprocess
import sys
import tempfile
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(
    os.path.abspath(__file__))))
JDK = os.path.expanduser("~/workspace/android-tools/jdk")
SDK = os.path.expanduser("~/workspace/android-tools/sdk")
BUILD_TOOLS = os.path.join(SDK, "build-tools", "36.0.0")
ANDROID_JAR = os.path.join(SDK, "platforms", "android-36", "android.jar")
KEYSTORE = os.path.join(ROOT, "tools", "debug.keystore")
PLUGIN_SRC = os.path.join(
    ROOT, "android_plugin", "src", "com", "tdmarena", "update",
    "TdmUpdatePlugin.java")
META_NAME = "org.godotengine.plugin.v2.TdmUpdate"
META_VALUE = "com.tdmarena.update.TdmUpdatePlugin"
PERMISSION = "android.permission.POST_NOTIFICATIONS"
ANDROID_NS = "http://schemas.android.com/apk/res/android"


def run(cmd, **kw):
    print("+", " ".join(cmd))
    env = kw.pop("env", dict(os.environ))
    env["JAVA_HOME"] = JDK
    env["PATH"] = os.path.join(JDK, "bin") + ":" + env.get("PATH", "")
    subprocess.run(cmd, check=True, env=env, **kw)


def godot_classes_jar(work):
    src_zip = os.path.expanduser(
        "~/.local/share/godot/export_templates/4.3.stable/"
        "android_source.zip")
    with zipfile.ZipFile(src_zip) as z:
        aar = z.read("libs/release/godot-lib.template_release.aar")
    aar_path = os.path.join(work, "godot-lib.aar")
    open(aar_path, "wb").write(aar)
    with zipfile.ZipFile(aar_path) as z:
        jar = z.read("classes.jar")
    jar_path = os.path.join(work, "godot-classes.jar")
    open(jar_path, "wb").write(jar)
    return jar_path


def build_dex(work):
    classes = os.path.join(work, "classes")
    os.makedirs(classes)
    run([os.path.join(JDK, "bin", "javac"), "-source", "8", "-target", "8",
         "-cp", ANDROID_JAR + ":" + godot_classes_jar(work),
         "-d", classes, PLUGIN_SRC],
        env={**os.environ, "JAVA_HOME": JDK})
    class_files = []
    for base, _dirs, files in os.walk(classes):
        for f in files:
            if f.endswith(".class"):
                class_files.append(os.path.join(base, f))
    dex_dir = os.path.join(work, "dex")
    os.makedirs(dex_dir)
    run([os.path.join(BUILD_TOOLS, "d8"), "--min-api", "21",
         "--lib", ANDROID_JAR, "--output", dex_dir] + class_files,
        env={**os.environ, "JAVA_HOME": JDK})
    return os.path.join(dex_dir, "classes.dex")


# ------------------------------------------------------- binary AXML edit
# Minimal Android binary XML editor: append strings to the string pool,
# insert two elements reusing existing attribute shapes.

class Axml:
    def __init__(self, data):
        self.data = bytearray(data)
        magic, _hdr, self.file_size = struct.unpack_from("<HHI", data, 0)
        assert magic == 0x0003, "not binary XML"
        self.chunks = []  # (type, offset, size)
        off = 8
        while off + 8 <= len(data):
            ctype, _h, size = struct.unpack_from("<HHI", data, off)
            if size < 8:
                break
            self.chunks.append([ctype, off, size])
            off += size
        self.pool_off = next(o for t, o, _s in self.chunks if t == 0x0001)
        self._parse_pool()

    def _parse_pool(self):
        d, o = self.data, self.pool_off
        _t, hdr, _size, count, styles, flags, strings_start, _ss = \
            struct.unpack_from("<HHIIIIII", d, o)
        self.pool_hdr = hdr
        self.pool_count = count
        self.pool_styles = styles
        self.pool_flags = flags
        self.pool_strings_start = strings_start
        self.utf8 = bool(flags & 0x100)
        self.offsets = list(struct.unpack_from("<%dI" % count, d, o + hdr))
        self.strings = [self._read_string(o + strings_start + rel)
                        for rel in self.offsets]

    def _read_string(self, pos):
        d = self.data
        if self.utf8:
            # u8 char len (maybe 2 bytes), u8 byte len (maybe 2), bytes, NUL
            p = pos
            for _ in range(2):
                b = d[p]; p += 1
                if b & 0x80:
                    p += 1
            end = d.index(b"\x00", p)
            return d[p:end].decode("utf-8")
        ln = struct.unpack_from("<H", d, pos)[0]
        p = pos + 2
        if ln & 0x8000:
            ln = ((ln & 0x7FFF) << 16) | struct.unpack_from("<H", d, p)[0]
            p += 2
        return d[p:p + ln * 2].decode("utf-16-le")

    def _encode_string(self, s):
        if self.utf8:
            raw = s.encode("utf-8")
            def enc_len(n):
                return bytes([n]) if n < 0x80 else bytes(
                    [0x80 | (n >> 8), n & 0xFF])
            return enc_len(len(s)) + enc_len(len(raw)) + raw + b"\x00"
        raw = s.encode("utf-16-le")
        return struct.pack("<H", len(s)) + raw + b"\x00\x00"

    def string_index(self, s):
        if s in self.strings:
            return self.strings.index(s)
        self.strings.append(s)
        return len(self.strings) - 1

    def rebuild_pool(self):
        # Rebuild the string-pool chunk with current self.strings.
        encoded, offsets, pos = [], [], 0
        for s in self.strings:
            offsets.append(pos)
            blob = self._encode_string(s)
            encoded.append(blob)
            pos += len(blob)
        strings_start = self.pool_hdr + 4 * len(self.strings) \
            + 4 * self.pool_styles
        body = b"".join(encoded)
        total = strings_start + len(body)
        total += (-total) % 4
        chunk = struct.pack("<HHIIIIII", 0x0001, self.pool_hdr, total,
                            len(self.strings), self.pool_styles,
                            self.pool_flags, strings_start, 0)
        chunk += struct.pack("<%dI" % len(offsets), *offsets)
        chunk += b"\x00" * (4 * self.pool_styles)
        chunk += body
        chunk += b"\x00" * (total - len(chunk))
        old_size = next(s for t, o, s in self.chunks
                        if o == self.pool_off)
        self.data[self.pool_off:self.pool_off + old_size] = chunk
        self._reindex()

    def _reindex(self):
        self.chunks = []
        off = 8
        while off + 8 <= len(self.data):
            ctype, _h, size = struct.unpack_from("<HHI", self.data, off)
            if size < 8:
                break
            self.chunks.append([ctype, off, size])
            off += size
        self.pool_off = next(o for t, o, _s in self.chunks if t == 0x0001)

    def fix_resource_map(self):
        # Resource map chunk (0x0180): one u32 per string; pad with 0
        # for appended strings (existing attr-name ids stay aligned).
        for t, o, size in self.chunks:
            if t == 0x0180:
                have = (size - 8) // 4
                need = len(self.strings)
                if need > have:
                    pad = b"\x00" * (4 * (need - have))
                    self.data[o + size:o + size] = pad
                    struct.pack_into("<I", self.data, o + 4,
                                     size + len(pad))
                    self._reindex()
                return

    def elements(self):
        """[(kind, name, offset, size)] kind=start/end for elements."""
        out = []
        for t, o, size in self.chunks:
            if t in (0x0102, 0x0103):  # start/end element
                ns, name = struct.unpack_from("<iI", self.data, o + 16)
                out.append(("start" if t == 0x0102 else "end",
                            self.strings[name], o, size))
        return out

    def make_element(self, name, attrs):
        """attrs: [(attr_name, value_string)] with android namespace."""
        ns_idx = self.string_index(ANDROID_NS)
        name_idx = self.string_index(name)
        attr_blob = b""
        for attr_name, value in attrs:
            attr_blob += struct.pack(
                "<iIIHBBI", ns_idx, self.string_index(attr_name),
                self.string_index(value), 8, 0, 0x03,
                self.string_index(value))
        start = struct.pack("<HHIIiiIHHHHHH", 0x0102, 16,
                            36 + len(attr_blob), 0, -1, -1, name_idx,
                            20, 20, len(attrs), 0, 0, 0) + attr_blob
        end = struct.pack("<HHIIiiI", 0x0103, 16, 24, 0, -1, -1, name_idx)
        return start + end

    def insert(self, pos, blob):
        self.data[pos:pos] = blob
        self._reindex()

    def finish(self):
        struct.pack_into("<I", self.data, 4, len(self.data))
        return bytes(self.data)


def edit_manifest(data):
    ax = Axml(data)
    if META_NAME in ax.strings:
        raise SystemExit("plugin meta-data already present; refusing")
    # Register all new strings first, rebuild pool + resource map,
    # then build elements (indices stable after rebuild).
    for s in (META_NAME, META_VALUE, PERMISSION, "uses-permission"):
        ax.string_index(s)
    ax.rebuild_pool()
    # NOTE: resource map intentionally untouched -- it only covers
    # the leading attribute-name strings; appended strings need no id.
    els = ax.elements()
    # uses-permission: right after <manifest ...> start element.
    manifest_start = next(e for e in els
                          if e[0] == "start" and e[1] == "manifest")
    ax.insert(manifest_start[2] + manifest_start[3],
              ax.make_element("uses-permission",
                              [("name", PERMISSION)]))
    # meta-data: inside <application>, before its first <activity>.
    els = ax.elements()
    app_idx = next(i for i, e in enumerate(els)
                   if e[0] == "start" and e[1] == "application")
    activity = next(e for e in els[app_idx:]
                    if e[0] == "start" and e[1] == "activity")
    ax.insert(activity[2],
              ax.make_element("meta-data",
                              [("name", META_NAME),
                               ("value", META_VALUE)]))
    return ax.finish()


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    if not args:
        print(__doc__)
        return 2
    apk_in = args[0]
    out = apk_in
    if "--out" in sys.argv:
        out = sys.argv[sys.argv.index("--out") + 1]
    tmp_root = os.path.join(ROOT, "builds", ".plugin-tmp")
    os.makedirs(tmp_root, exist_ok=True)
    work = tempfile.mkdtemp(prefix="tdm-plugin-", dir=tmp_root)
    dex = build_dex(work)
    print("plugin dex:", dex, os.path.getsize(dex), "bytes")
    if "--dex-only" in sys.argv:
        shutil.copy(dex, os.path.join(ROOT, "builds",
                                      "tdm_update_plugin.dex"))
        print("dex copied to builds/tdm_update_plugin.dex")
        return 0
    with zipfile.ZipFile(apk_in) as z:
        names = z.namelist()
        manifest = z.read("AndroidManifest.xml")
        entries = [(info, z.read(info.filename)) for info in z.infolist()
                   if not info.filename.startswith("META-INF/")]
    dex_nums = [int(n[7:-4]) if n != "classes.dex" else 1
                for n in names
                if n.startswith("classes") and n.endswith(".dex")]
    new_dex_name = "classes%d.dex" % (max(dex_nums) + 1)
    print("injecting as", new_dex_name)
    unsigned = os.path.join(work, "unsigned.apk")
    with zipfile.ZipFile(unsigned, "w", zipfile.ZIP_DEFLATED) as z:
        for info, blob in entries:
            if info.filename == "AndroidManifest.xml":
                blob = edit_manifest(blob)
            # Preserve stored (uncompressed) entries, e.g. .so files,
            # so zipalign/native loading keep working.
            zi = zipfile.ZipInfo(info.filename, info.date_time)
            zi.compress_type = info.compress_type
            zi.external_attr = info.external_attr
            z.writestr(zi, blob)
        z.writestr(new_dex_name, open(dex, "rb").read())
    aligned = os.path.join(work, "aligned.apk")
    run([os.path.join(BUILD_TOOLS, "zipalign"), "-f", "-p", "4",
         unsigned, aligned])
    env = {**os.environ, "JAVA_HOME": JDK}
    run([os.path.join(BUILD_TOOLS, "apksigner"), "sign",
         "--ks", KEYSTORE, "--ks-key-alias", "androiddebugkey",
         "--ks-pass", "pass:android", "--key-pass", "pass:android",
         "--out", out, aligned], env=env)
    run([os.path.join(BUILD_TOOLS, "apksigner"), "verify",
         "--verbose", out], env=env)
    print("OK:", out, os.path.getsize(out), "bytes")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
