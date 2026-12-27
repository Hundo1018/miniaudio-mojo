"""ns per sample of the byte reinterpretations and two converters, best of 7 (4096 and 1M samples)."""
from std.memory import ArcPointer
from std.time import perf_counter_ns
from std.benchmark import keep
from miniaudio._lib import MaLib
from miniaudio.pcm_convert import *

def main() raises:
    var lib = ArcPointer(MaLib.default())
    for n in [4096, 1 << 20]:
        var f = List[Float32](capacity=n)
        var s = List[Int16](capacity=n)
        for i in range(n):
            f.append(Float32(i % 100) * 0.01)
            s.append(Int16(i % 30000))
        var b = f32_to_bytes(f)
        var reps = (1 << 22) // n
        var best: List[Float64] = [1e9, 1e9, 1e9, 1e9]
        for _ in range(7):
            var t0 = perf_counter_ns()
            for _ in range(reps):
                keep(f32_to_bytes(f)[n])
            var t1 = perf_counter_ns()
            for _ in range(reps):
                keep(bytes_to_f32(b)[n - 1])
            var t2 = perf_counter_ns()
            for _ in range(reps):
                keep(convert_s16_to_f32(lib, s)[n - 1])
            var t3 = perf_counter_ns()
            for _ in range(reps):
                keep(convert_f32_to_f32(lib, f)[n - 1])
            var t4 = perf_counter_ns()
            var d: List[Float64] = [Float64(t1 - t0), Float64(t2 - t1), Float64(t3 - t2), Float64(t4 - t3)]
            for k in range(4):
                best[k] = min(best[k], d[k] / Float64(reps * n))
        print(n, "f32_to_bytes", best[0], "bytes_to_f32", best[1], "s16_to_f32", best[2], "f32_to_f32", best[3])
