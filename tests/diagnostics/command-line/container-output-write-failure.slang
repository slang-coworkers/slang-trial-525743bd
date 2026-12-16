// A container output (`.slang-module`, `.zip`, `.dir`) that slangc can't write must fail the
// compile with an error, as an ordinary target output does with E00004. FileCheck sees the whole
// output, so each case checks the result code as well as the diagnostic.
//
// These cases write under a path whose parent is this test file, so the write can never succeed.
// The full compile and `-skip-codegen` reach the container write from different callers.

//DIAGNOSTIC_TEST:SIMPLE(filecheck=MODULE): -o tests/diagnostics/command-line/container-output-write-failure.slang/x.slang-module
//DIAGNOSTIC_TEST:SIMPLE(filecheck=ZIP): -target spirv -entry computeMain -stage compute -o tests/diagnostics/command-line/container-output-write-failure.slang/x.zip
//DIAGNOSTIC_TEST:SIMPLE(filecheck=DIR): -o tests/diagnostics/command-line/container-output-write-failure.slang/x.dir
//DIAGNOSTIC_TEST:SIMPLE(filecheck=SKIP): -skip-codegen -o tests/diagnostics/command-line/container-output-write-failure.slang/x.slang-module

// A single-file `.slang-module` holds one artifact. With target code as well as IR, the container
// has no single artifact to write, so this fails even in a writable directory.
//DIAGNOSTIC_TEST:SIMPLE(filecheck=MULTI): -target spirv -entry computeMain -stage compute -o tests/diagnostics/command-line/container-output-write-failure-multi.slang-module

// A host-callable result is a loaded library, not a blob, so it can't be put in a container.
//DIAGNOSTIC_TEST:SIMPLE(filecheck=BLOB): -target host-callable -entry computeMain -stage compute -o tests/diagnostics/command-line/container-output-write-failure.slang/x.zip

RWStructuredBuffer<int> outputBuffer;

[numthreads(1, 1, 1)]
void computeMain(uint3 tid: SV_DispatchThreadID)
{
    outputBuffer[tid.x] = 1;
}

// MODULE: result code = -1
// MODULE-NOT: error[
// MODULE: error[E00004]: cannot write output file 'tests/diagnostics/command-line/container-output-write-failure.slang/x.slang-module'
// MODULE-NOT: error[

// ZIP: result code = -1
// ZIP-NOT: error[
// ZIP: error[E00004]: cannot write output file 'tests/diagnostics/command-line/container-output-write-failure.slang/x.zip'
// ZIP-NOT: error[

// DIR: result code = -1
// DIR-NOT: error[
// DIR: error[E00004]: cannot write output file 'tests/diagnostics/command-line/container-output-write-failure.slang/x.dir'
// DIR-NOT: error[

// SKIP: result code = -1
// SKIP-NOT: error[
// SKIP: error[E00004]: cannot write output file 'tests/diagnostics/command-line/container-output-write-failure.slang/x.slang-module'
// SKIP-NOT: error[

// MULTI: result code = -1
// MULTI-NOT: error[
// MULTI: error[E00004]: cannot write output file 'tests/diagnostics/command-line/container-output-write-failure-multi.slang-module'
// MULTI-NOT: error[

// BLOB: result code = -1
// BLOB-NOT: error[
// BLOB: error[E00098]: cannot access as a blob
// BLOB-NOT: error[
