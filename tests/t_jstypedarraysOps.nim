discard """
  targets: "js"
"""

import std/unittest
import std/jsffi
import jsbuiltins/[jsarrays, jstypedarrays, jstypedarraysOps]

const
  uniHello = "你好"
  uniHelloNums = [
    uint8 228, 189, 160, 229, 165, 189]
test "unicode toUint8Array":
  let u8 = newUint8Array uniHelloNums
  check uniHello.toUint8Array == u8
  check cstring(uniHello).toUint8Array == u8

suite "toNimString":
  test "var":
    var s = "abc"
    check s.toJs[:string].isArray()
  test "var unicode":
    var s = uniHello
    let sJs = s.toJs[:string]
    check sJs.isArray()

    let res = sJs.to JsArray[cint]
    check res.len == uniHelloNums.len
    for i, e in res:
      check e == uniHelloNums[i].cint


