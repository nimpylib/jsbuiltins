
import ./jstypedarrays
import ./[jsarraybuffer, jsbuffer, jsencodings]
export jstypedarrays
# XXX: this relies on assumption: Nim openArray[char] is represeted as
#  UTF-8 Array[number] or Uint8[Clamped]Array/Int8Array in js.
# tho it's correct currently, no gurantee from official.
proc toUint8Array*(s: openArray[char]): TypedArray[uint8, ArrayBuffer] {.
  importjs: "Uint8Array.from(#)".}

proc toUint8Array*(s: cstring): TypedArray[uint8, ArrayBuffer] =
  ## NOTE: returns utf-8 bytes
  newTextEncoder().encode(s)

type SomeInt8TypedArray = TypedArray[int8, auto] | TypedArray[uint8, auto] | Buffer
# XXX: this relies on assumption: Nim's string is represented as Array[number]
proc toNimString*(arr: SomeInt8TypedArray): string {.
  importjs: "Array.from(#)".}
proc addSmall(s: var string, arr: auto) =
  ## the same affect of `s.add arr.toNimString`_, but faster
  {.emit: [s, ".push.apply(", s, ", ", arr, ")"].}

const JsMaxStackLevel = high int16 # in some impl, it's around uint16.high, we just pick a small one
proc add*(s: var string, arr: SomeInt8TypedArray) =
  if arr.length > JsMaxStackLevel:
    for i in arr:
      s.add cast[char](i)
  else:
    s.addSmall arr

# NOTE: jsffi.toJs(string) is specially overloaded,
#  converting an js Array to js string
when not defined(release):
  # one-time runtime assert
  when defined(nimPreviewSlimSystem):
    import std/assertions
  import std/jsffi
  import ./jsarrays
  using s: string
  proc isArray(s): bool =
    s.toJs[:string].isArray()
  proc isUtf8Array(s; arr: openArray[int]) =
    proc length(s): cint {.importjs: "#.length".}
    proc at(s; i: int): cint {.importjs: "#[#]".}
    assert s.isArray
    assert s.length == arr.len
    for i, e in arr:
      assert s.at(i) == cint e

  isUtf8Array "÷", [0xc3, 0xb7]

  block:
    var s = "abc"
    assert s.isArray()

