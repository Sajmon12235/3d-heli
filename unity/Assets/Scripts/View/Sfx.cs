using System;
using System.Collections.Generic;
using UnityEngine;

namespace HeliAttack.View
{
    /// Dźwięki liczone w kodzie, bez nagrań
    public class Sfx
    {
        public const int Rate = 32000;
        readonly AudioSource[] pool = new AudioSource[14]; readonly AudioSource rotor; readonly Dictionary<string, AudioClip> clips = new Dictionary<string, AudioClip>(); int next; readonly Dictionary<string, float> last = new Dictionary<string, float>();

        public Sfx(Transform root)
        {
            foreach (var p in Synth.All()) { var c = AudioClip.Create(p.Key, p.Value.Length, 1, Rate, false); c.SetData(p.Value, 0); clips[p.Key] = c; }
            for (int i = 0; i < pool.Length; i++) pool[i] = Source(root);
            rotor = Source(root); rotor.clip = clips["rotor"]; rotor.loop = true; rotor.volume = 0; rotor.Play();
        }
        static AudioSource Source(Transform root) { var g = new GameObject("audio"); g.transform.SetParent(root, false); var s = g.AddComponent<AudioSource>(); s.playOnAwake = false; s.spatialBlend = 0; return s; }

        public void Play(string name, float volume, float pitch = 1, float gap = .03f)
        {
            if (volume < .01f || last.TryGetValue(name, out var t) && Time.unscaledTime - t < gap) return; last[name] = Time.unscaledTime;
            var s = pool[next]; next = (next + 1) % pool.Length; s.Stop(); s.clip = clips[name]; s.volume = volume; s.pitch = pitch * UnityEngine.Random.Range(.96f, 1.04f); s.Play();
        }
        public void Rotor(float volume, float pitch) { rotor.volume = Mathf.MoveTowards(rotor.volume, volume, Time.unscaledDeltaTime); rotor.pitch = Mathf.Lerp(rotor.pitch, pitch, .08f); }
    }

    public static class Synth
    {
        public static Dictionary<string, float[]> All()
        {
            var r = new System.Random(5); Func<float> n = () => (float)r.NextDouble() * 2 - 1;
            return new Dictionary<string, float[]>
            {
                { "rotor", Rotor(n) }, { "gun", Burst(n, .1f, 1500, 300, 45, .5f, 150, 60) }, { "cannon", Burst(n, .42f, 2600, 180, 11, .9f, 92, 38) }, { "boom", Burst(n, 1.9f, 1500, 60, 2.6f, .8f, 60, 26) },
                { "rocket", Whoosh(n) }, { "shell", Burst(n, .5f, 700, 80, 8, .8f, 80, 34) }, { "foe", Burst(n, .09f, 1300, 400, 50, .4f, 190, 80) },
                { "ping", Tone(.12f, 1250, 1250, 18) }, { "good", Notes(new[] { 523f, 659f, 784f }, .11f) }, { "click", Tone(.18f, 330, 245, 12) }
            };
        }
        static float[] New(float t) { return new float[(int)(t * Sfx.Rate)]; }
        static float[] Norm(float[] a, float to) { float m = .0001f; foreach (var x in a) m = Math.Max(m, Math.Abs(x)); for (int i = 0; i < a.Length; i++) a[i] = a[i] / m * to; return a; }

        // szum przez filtr dolnoprzepustowy, który się zamyka, plus opadający ton
        static float[] Burst(Func<float> n, float len, float f0, float f1, float decay, float tone, float t0, float t1)
        {
            var a = New(len); float lp = 0, lp2 = 0, ph = 0;
            for (int i = 0; i < a.Length; i++)
            {
                float t = i / (float)Sfx.Rate, u = t / len, fc = f0 * (float)Math.Pow(f1 / f0, u), k = 1 - (float)Math.Exp(-6.283f * fc / Sfx.Rate); lp += (n() - lp) * k; lp2 += (lp - lp2) * k;
                ph += 6.283f * (t0 * (float)Math.Pow(t1 / t0, u)) / Sfx.Rate; float e = (float)Math.Exp(-t * decay) * Math.Min(1, t * 900) * Math.Min(1, (len - t) * 60); a[i] = (lp2 * 2.6f + (float)Math.Sin(ph) * tone) * e;
            }
            return Norm(a, .9f);
        }
        static float[] Whoosh(Func<float> n)
        {
            var a = New(.8f); float lo = 0, hi = 0; for (int i = 0; i < a.Length; i++) { float t = i / (float)Sfx.Rate, u = t / .8f, k = 1 - (float)Math.Exp(-6.283f * (500 + 2200 * u) / Sfx.Rate); float x = n(); lo += (x - lo) * k; hi += (lo - hi) * .02f; a[i] = (lo - hi) * Math.Min(1, t * 40) * (1 - u) * (1 - u); }
            return Norm(a, .8f);
        }
        static float[] Tone(float len, float f0, float f1, float decay) { var a = New(len); float ph = 0; for (int i = 0; i < a.Length; i++) { float t = i / (float)Sfx.Rate; ph += 6.283f * (f0 + (f1 - f0) * t / len) / Sfx.Rate; a[i] = (float)Math.Sin(ph) * (float)Math.Exp(-t * decay) * Math.Min(1, t * 400) * Math.Min(1, (len - t) * 200) * .7f; } return a; }
        static float[] Notes(float[] f, float step) { var a = New(step * f.Length + .25f); for (int k = 0; k < f.Length; k++) { int o = (int)(k * step * Sfx.Rate); for (int i = 0; o + i < a.Length; i++) { float t = i / (float)Sfx.Rate; a[o + i] += (float)Math.Sin(6.283f * f[k] * t) * (float)Math.Exp(-t * 9) * Math.Min(1, t * 300) * .4f; } } for (int i = 1; i <= 800; i++) a[a.Length - i] *= i / 800f; return a; }

        // cztery uderzenia łopat w pętli; szum jest zapętlony razem z nimi, żeby nic nie stukało na łączeniu
        static float[] Rotor(Func<float> n)
        {
            int per = Sfx.Rate / 11, len = per * 4; var a = new float[len]; var noise = new float[len]; for (int i = 0; i < len; i++) noise[i] = n(); float lp = 0;
            for (int pass = 0; pass < 2; pass++) for (int i = 0; i < len; i++) { lp += (noise[i] - lp) * .05f; float u = i % per / (float)per, e = (float)Math.Exp(-u * 5) * Math.Min(1, u * 25); a[i] = lp * (.35f + 2.2f * e) + (float)Math.Sin(6.283f * u * 6) * e * .16f + (float)Math.Sin(6.283f * i * 88 / len) * .03f; }
            return Norm(a, .8f);
        }
    }
}
