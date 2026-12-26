"""Binding layer: raw 1:1 wrappers over the sync / job / log / slot shim.

Policy-free: marshals Mojo types to the C ABI and returns raw ma_result codes
or Ma* out-param pairs. No lifecycle / error policy; that lives in sync.mojo.

Four small families that miniaudio builds everything else out of: the sync
primitives (mutex, event, semaphore, fence, and the two async notification
shapes), the job queue, the logger, and the slot allocator. All in-memory, so
all deterministic.

The waiting calls are bound as they are. Signal before you wait: an unsignalled
`event_wait` blocks forever, and so does `semaphore_wait` at a count of zero.

Two things need C the shim has to supply: `ma_log_register_callback` takes a
function pointer, so the shim owns a callback that counts messages, and
`ma_log_postv` takes a va_list, which the shim builds in a variadic wrapper.
`ma_job` has no safe Mojo home either, so the queue uses a shim-owned job slot.
"""

from miniaudio._cptr import COpaquePtr, Handle, HandleArg, live, nullable
from miniaudio._lib import MaLib
from miniaudio.result import MaResult
from miniaudio._ffi.decoder_raw import MaCount
from miniaudio._ffi.device_raw import MaUInt, MaBool, MaText
from miniaudio._ffi.resource_manager_raw import MaResultCode


# ---- ma_mutex ----


def mutex_alloc(lib: MaLib) -> Optional[Handle["mutex"]]:
    return live["mutex"](lib.call["ma_shim_mutex_alloc", COpaquePtr]())


def mutex_free(lib: MaLib, h: HandleArg["mutex"]):
    lib.call["ma_shim_mutex_free", NoneType](h.raw)


def mutex_init(lib: MaLib, h: HandleArg["mutex"]) -> MaResult:
    return MaResult(lib.call["ma_shim_mutex_init", Int32](h.raw))


def mutex_uninit(lib: MaLib, h: HandleArg["mutex"]) -> MaResult:
    return MaResult(lib.call["ma_shim_mutex_uninit", Int32](h.raw))


def mutex_lock(lib: MaLib, h: HandleArg["mutex"]) -> MaResult:
    return MaResult(lib.call["ma_shim_mutex_lock", Int32](h.raw))


def mutex_unlock(lib: MaLib, h: HandleArg["mutex"]) -> MaResult:
    return MaResult(lib.call["ma_shim_mutex_unlock", Int32](h.raw))


# ---- ma_event ----


def event_alloc(lib: MaLib) -> Optional[Handle["event"]]:
    return live["event"](lib.call["ma_shim_event_alloc", COpaquePtr]())


def event_free(lib: MaLib, h: HandleArg["event"]):
    lib.call["ma_shim_event_free", NoneType](h.raw)


def event_init(lib: MaLib, h: HandleArg["event"]) -> MaResult:
    return MaResult(lib.call["ma_shim_event_init", Int32](h.raw))


def event_uninit(lib: MaLib, h: HandleArg["event"]) -> MaResult:
    return MaResult(lib.call["ma_shim_event_uninit", Int32](h.raw))


def event_signal(lib: MaLib, h: HandleArg["event"]) -> MaResult:
    return MaResult(lib.call["ma_shim_event_signal", Int32](h.raw))


def event_wait(lib: MaLib, h: HandleArg["event"]) -> MaResult:
    """Blocks until signalled — signal first or this never returns."""
    return MaResult(lib.call["ma_shim_event_wait", Int32](h.raw))


# ---- ma_semaphore ----


def semaphore_alloc(lib: MaLib) -> Optional[Handle["semaphore"]]:
    return live["semaphore"](lib.call["ma_shim_semaphore_alloc", COpaquePtr]())


def semaphore_free(lib: MaLib, h: HandleArg["semaphore"]):
    lib.call["ma_shim_semaphore_free", NoneType](h.raw)


def semaphore_init(lib: MaLib, h: HandleArg["semaphore"], initial_value: Int) -> MaResult:
    return MaResult(lib.call["ma_shim_semaphore_init", Int32](h.raw, Int32(initial_value)))


def semaphore_uninit(lib: MaLib, h: HandleArg["semaphore"]) -> MaResult:
    return MaResult(lib.call["ma_shim_semaphore_uninit", Int32](h.raw))


def semaphore_release(lib: MaLib, h: HandleArg["semaphore"]) -> MaResult:
    return MaResult(lib.call["ma_shim_semaphore_release", Int32](h.raw))


def semaphore_wait(lib: MaLib, h: HandleArg["semaphore"]) -> MaResult:
    """Blocks until signalled — signal first or this never returns."""
    return MaResult(lib.call["ma_shim_semaphore_wait", Int32](h.raw))


# ---- ma_fence ----


def fence_alloc(lib: MaLib) -> Optional[Handle["fence"]]:
    return live["fence"](lib.call["ma_shim_fence_alloc", COpaquePtr]())


def fence_free(lib: MaLib, h: HandleArg["fence"]):
    lib.call["ma_shim_fence_free", NoneType](h.raw)


def fence_init(lib: MaLib, h: HandleArg["fence"]) -> MaResult:
    return MaResult(lib.call["ma_shim_fence_init", Int32](h.raw))


def fence_uninit(lib: MaLib, h: HandleArg["fence"]) -> MaResult:
    return MaResult(lib.call["ma_shim_fence_uninit", Int32](h.raw))


def fence_acquire(lib: MaLib, h: HandleArg["fence"]) -> MaResult:
    return MaResult(lib.call["ma_shim_fence_acquire", Int32](h.raw))


def fence_release(lib: MaLib, h: HandleArg["fence"]) -> MaResult:
    return MaResult(lib.call["ma_shim_fence_release", Int32](h.raw))


def fence_wait(lib: MaLib, h: HandleArg["fence"]) -> MaResult:
    """Blocks until signalled — signal first or this never returns."""
    return MaResult(lib.call["ma_shim_fence_wait", Int32](h.raw))


# ---- ma_async_notification_event ----


def async_event_alloc(lib: MaLib) -> Optional[Handle["async_event"]]:
    return live["async_event"](lib.call["ma_shim_async_event_alloc", COpaquePtr]())


def async_event_free(lib: MaLib, h: HandleArg["async_event"]):
    lib.call["ma_shim_async_event_free", NoneType](h.raw)


def async_event_init(lib: MaLib, h: HandleArg["async_event"]) -> MaResult:
    return MaResult(lib.call["ma_shim_async_event_init", Int32](h.raw))


def async_event_uninit(lib: MaLib, h: HandleArg["async_event"]) -> MaResult:
    return MaResult(lib.call["ma_shim_async_event_uninit", Int32](h.raw))


def async_event_signal(lib: MaLib, h: HandleArg["async_event"]) -> MaResult:
    return MaResult(lib.call["ma_shim_async_event_signal", Int32](h.raw))


def async_event_wait(lib: MaLib, h: HandleArg["async_event"]) -> MaResult:
    """Blocks until signalled — signal first or this never returns."""
    return MaResult(lib.call["ma_shim_async_event_wait", Int32](h.raw))


# ---- ma_async_notification_poll ----


def async_poll_alloc(lib: MaLib) -> Optional[Handle["async_poll"]]:
    return live["async_poll"](lib.call["ma_shim_async_poll_alloc", COpaquePtr]())


def async_poll_free(lib: MaLib, h: HandleArg["async_poll"]):
    lib.call["ma_shim_async_poll_free", NoneType](h.raw)


def async_poll_init(lib: MaLib, h: HandleArg["async_poll"]) -> MaResult:
    return MaResult(lib.call["ma_shim_async_poll_init", Int32](h.raw))


def async_poll_is_signalled(lib: MaLib, h: HandleArg["async_poll"]) -> MaBool:
    var holder = [Int32(0)]
    var code = MaResult(
        lib.call["ma_shim_async_poll_is_signalled", Int32](
            h.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaBool(code, holder[0] != Int32(0))


def async_poll_signal(lib: MaLib, h: HandleArg["async_poll"]) -> MaResult:
    """Signals through the generic notification entry point."""
    return MaResult(lib.call["ma_shim_async_poll_signal", Int32](h.raw))


# ================= job queue =================


def job_queue_alloc(lib: MaLib) -> Optional[Handle["job_queue"]]:
    return live["job_queue"](lib.call["ma_shim_job_queue_alloc", COpaquePtr]())


def job_queue_free(lib: MaLib, q: HandleArg["job_queue"]):
    lib.call["ma_shim_job_queue_free", NoneType](q.raw)


def job_queue_get_heap_size(
    lib: MaLib, flags: UInt32 = 0, capacity: UInt32 = 16
) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_job_queue_get_heap_size", Int32](
            flags, capacity, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def job_queue_init(
    lib: MaLib, q: HandleArg["job_queue"], flags: UInt32 = 0, capacity: UInt32 = 16
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_job_queue_init", Int32](q.raw, flags, capacity)
    )


def job_queue_init_preallocated(
    lib: MaLib, q: HandleArg["job_queue"], flags: UInt32 = 0, capacity: UInt32 = 16
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_job_queue_init_preallocated", Int32](
            q.raw, flags, capacity
        )
    )


def job_queue_uninit(lib: MaLib, q: HandleArg["job_queue"]) -> MaResult:
    return MaResult(lib.call["ma_shim_job_queue_uninit", Int32](q.raw))


def job_queue_post(lib: MaLib, q: HandleArg["job_queue"], job_code: UInt32) -> MaResult:
    """Builds a job of that type code and posts it."""
    return MaResult(lib.call["ma_shim_job_queue_post", Int32](q.raw, job_code))


def job_queue_next(lib: MaLib, q: HandleArg["job_queue"]) -> MaResultCode:
    """Pops a job into the shim's slot; the value is the job's type code."""
    var holder = [Int32(-1)]
    var code = MaResult(
        lib.call["ma_shim_job_queue_next", Int32](q.raw, nullable(holder.unsafe_ptr()))
    )
    return MaResultCode(code, Int(holder[0]))


def job_queue_process(lib: MaLib, q: HandleArg["job_queue"]) -> MaResult:
    """Runs the job in the shim's slot."""
    return MaResult(lib.call["ma_shim_job_queue_process", Int32](q.raw))


# ================= log =================


def log_alloc(lib: MaLib) -> Optional[Handle["log"]]:
    return live["log"](lib.call["ma_shim_log_alloc", COpaquePtr]())


def log_free(lib: MaLib, lg: HandleArg["log"]):
    lib.call["ma_shim_log_free", NoneType](lg.raw)


def log_init(lib: MaLib, lg: HandleArg["log"]) -> MaResult:
    return MaResult(lib.call["ma_shim_log_init", Int32](lg.raw))


def log_uninit(lib: MaLib, lg: HandleArg["log"]) -> MaResult:
    return MaResult(lib.call["ma_shim_log_uninit", Int32](lg.raw))


def log_post(lib: MaLib, lg: HandleArg["log"], level: UInt32, message: String) -> MaResult:
    var message_c = message + "\x00"
    return MaResult(
        lib.call["ma_shim_log_post", Int32](
            lg.raw, level, nullable(message_c.as_bytes().unsafe_ptr())
        )
    )


def log_postf(
    lib: MaLib, lg: HandleArg["log"], level: UInt32, format: String, arg: String
) -> MaResult:
    """`format` takes exactly one %s, filled with `arg`."""
    var format_c = format + "\x00"
    var arg_c = arg + "\x00"
    return MaResult(
        lib.call["ma_shim_log_postf", Int32](
            lg.raw, level, nullable(format_c.as_bytes().unsafe_ptr()), nullable(arg_c.as_bytes().unsafe_ptr())
        )
    )


def log_postv(
    lib: MaLib, lg: HandleArg["log"], level: UInt32, format: String, arg: String
) -> MaResult:
    """The va_list form, which the shim builds on this side of the boundary."""
    var format_c = format + "\x00"
    var arg_c = arg + "\x00"
    return MaResult(
        lib.call["ma_shim_log_postv", Int32](
            lg.raw, level, nullable(format_c.as_bytes().unsafe_ptr()), nullable(arg_c.as_bytes().unsafe_ptr())
        )
    )


def log_register_callback(lib: MaLib, lg: HandleArg["log"]) -> MaResult:
    """Registers the shim's counting callback."""
    return MaResult(lib.call["ma_shim_log_register_callback", Int32](lg.raw))


def log_unregister_callback(lib: MaLib, lg: HandleArg["log"]) -> MaResult:
    return MaResult(lib.call["ma_shim_log_unregister_callback", Int32](lg.raw))


def log_message_count(lib: MaLib, lg: HandleArg["log"]) -> MaUInt:
    """How many messages the registered callback has seen."""
    var holder = [UInt32(0)]
    var code = MaResult(
        lib.call["ma_shim_log_message_count", Int32](
            lg.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaUInt(code, holder[0])


def log_level_to_string(lib: MaLib, level: UInt32) -> MaText:
    var buf = List[UInt8](capacity=32)
    buf.resize(32, UInt8(0))
    var code = MaResult(
        lib.call["ma_shim_log_level_to_string", Int32](
            level, nullable(buf.unsafe_ptr()), UInt32(32)
        )
    )
    return MaText(code, String(unsafe_from_utf8_ptr=buf.unsafe_ptr()))


# ================= slot allocator =================


def slot_allocator_alloc(lib: MaLib) -> Optional[Handle["slot_allocator"]]:
    return live["slot_allocator"](lib.call["ma_shim_slot_allocator_alloc", COpaquePtr]())


def slot_allocator_free(lib: MaLib, a: HandleArg["slot_allocator"]):
    lib.call["ma_shim_slot_allocator_free", NoneType](a.raw)


def slot_allocator_get_heap_size(lib: MaLib, capacity: UInt32) -> MaCount:
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_slot_allocator_get_heap_size", Int32](
            capacity, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def slot_allocator_init(lib: MaLib, a: HandleArg["slot_allocator"], capacity: UInt32) -> MaResult:
    return MaResult(
        lib.call["ma_shim_slot_allocator_init", Int32](a.raw, capacity)
    )


def slot_allocator_init_preallocated(
    lib: MaLib, a: HandleArg["slot_allocator"], capacity: UInt32
) -> MaResult:
    return MaResult(
        lib.call["ma_shim_slot_allocator_init_preallocated", Int32](
            a.raw, capacity
        )
    )


def slot_allocator_uninit(lib: MaLib, a: HandleArg["slot_allocator"]) -> MaResult:
    return MaResult(lib.call["ma_shim_slot_allocator_uninit", Int32](a.raw))


def slot_allocator_alloc_slot(lib: MaLib, a: HandleArg["slot_allocator"]) -> MaCount:
    """Claims a slot; the value is its index."""
    var holder = [UInt64(0)]
    var code = MaResult(
        lib.call["ma_shim_slot_allocator_alloc_slot", Int32](
            a.raw, nullable(holder.unsafe_ptr())
        )
    )
    return MaCount(code, holder[0])


def slot_allocator_free_slot(lib: MaLib, a: HandleArg["slot_allocator"], slot: UInt64) -> MaResult:
    return MaResult(
        lib.call["ma_shim_slot_allocator_free_slot", Int32](a.raw, slot)
    )


def log_borrow_engine(
    lib: MaLib,
    lg: HandleArg["log"],
    engine: HandleArg["engine"],
) -> MaResult:
    """Make `lg` a non-owning view of the engine's log (ma_engine_get_log)."""
    return MaResult(lib.call["ma_shim_log_borrow_engine", Int32](lg.raw, engine.raw))
