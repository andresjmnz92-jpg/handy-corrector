// Handy le pasa el texto dictado; corrige con palabras.txt y lo escribe en la ventana activa.
using System; using System.IO; using System.Text; using System.Text.RegularExpressions; using System.Runtime.InteropServices; using System.Threading; using System.Collections.Generic;
static class P {
  [StructLayout(LayoutKind.Sequential)] struct KI { public ushort vk, scan; public uint flags, time; public IntPtr extra; }
  [StructLayout(LayoutKind.Sequential)] struct MI { public int dx, dy; public uint data, flags, time; public IntPtr extra; }
  [StructLayout(LayoutKind.Explicit)] struct U { [FieldOffset(0)] public MI mi; [FieldOffset(0)] public KI ki; }
  [StructLayout(LayoutKind.Sequential)] struct INPUT { public uint type; public U u; }
  [DllImport("user32.dll", SetLastError=true)] static extern uint SendInput(uint n, INPUT[] i, int size);
  [DllImport("user32.dll")] static extern short GetAsyncKeyState(int k);
  // Regla simple ("si corre"): palabras completas. Con \ ( [ | ? * es una expresión regular; si está mal escrita, se toma como texto.
  static string Patron(string p) {
    string literal = @"(?<!\w)" + Regex.Escape(p).Replace(@"\ ", @"\s+") + @"(?!\w)";
    if (p.IndexOfAny(new[]{'\\','(','[','|','?','*'}) < 0) return literal;
    try { new Regex(p); return p; } catch (ArgumentException) { return literal; }
  }
  static string Fix(string t) {
    try {
      string f = Path.Combine(AppDomain.CurrentDomain.BaseDirectory, "palabras.txt");
      foreach (string l in File.ReadAllLines(f, Encoding.UTF8)) {
        int k = l.IndexOf("=>"); if (l.StartsWith("#") || k < 1) continue;
        string mal = l.Substring(0, k).Trim(), bien = Regex.Replace(l.Substring(k + 2), @"\s#\s.*$", "").Trim();
        if (mal == "" || bien == "") continue;
        try { t = Regex.Replace(t, Patron(mal), bien.Replace("$", "$$"), RegexOptions.IgnoreCase | RegexOptions.CultureInvariant, TimeSpan.FromMilliseconds(200)); } catch { }
      }
    } catch { }
    return t;
  }
  static int Main(string[] a) {
    if (a.Length == 0) return 0;
    if (a[0] == "--prueba" && a.Length == 3) { // archivo de entrada, archivo de salida
      var o = new List<string>(); foreach (string l in File.ReadAllLines(a[1], Encoding.UTF8)) o.Add(Fix(l));
      File.WriteAllLines(a[2], o.ToArray(), new UTF8Encoding(false)); return 0; }
    string t = Fix(a[0]).Replace("\r", "").Replace("\n", " ");
    // espera a que sueltes Ctrl, Shift, Alt y Windows
    for (int i = 0; i < 150; i++) { bool d = false; foreach (int k in new[]{0x10,0x11,0x12,0x5B,0x5C}) if ((GetAsyncKeyState(k) & 0x8000) != 0) d = true; if (!d) break; Thread.Sleep(10); }
    for (int s = 0; s < t.Length; s += 40) {
      string p = t.Substring(s, Math.Min(40, t.Length - s)); var q = new INPUT[p.Length * 2];
      for (int i = 0; i < p.Length; i++) for (int u = 0; u < 2; u++) { q[i*2+u].type = 1; q[i*2+u].u.ki.scan = p[i]; q[i*2+u].u.ki.flags = (uint)(u == 0 ? 4 : 6); }
      if (SendInput((uint)q.Length, q, Marshal.SizeOf(typeof(INPUT))) != q.Length) return 1;
      Thread.Sleep(4);
    }
    return 0;
  }
}
