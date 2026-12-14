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
let uniU8 = newUint8Array uniHelloNums
test "unicode toUint8Array":
  let u8 = uniHello.toUint8Array
  check u8 == uniU8
  check u8.toNimString == uniHello
  check cstring(uniHello).toUint8Array == uniU8

test "add array to string":
  var s = "a"
  s.add uniU8
  check s[0] == 'a'
  check s[1..^1] == uniHello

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


