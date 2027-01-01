import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';

typedef _EnumC = Int32 Function(
  IntPtr,
  Pointer<IntPtr>,
  Uint32,
  Pointer<Uint32>,
);
typedef _EnumDart = int Function(int, Pointer<IntPtr>, int, Pointer<Uint32>);
typedef _NameC = Uint32 Function(IntPtr, IntPtr, Pointer<Utf16>, Uint32);
typedef _NameDart = int Function(int, int, Pointer<Utf16>, int);

/// Where each library is loaded in this run: file name → base address.
///
/// Windows loads libraries at different addresses on every start, and our
/// crash server keeps only the raw addresses of a native crash. With these
/// bases an address becomes «library + offset», which the build's symbols
/// turn into a function name (tools/symbolicate_windows.py).
///
/// File names only, never the folder (it can hold the user's name).
Map<String, String> windowsModules() {
  if (!Platform.isWindows) return const {};
  final kernel = DynamicLibrary.open('kernel32.dll');
  final process = kernel.lookupFunction<IntPtr Function(), int Function()>(
    'GetCurrentProcess',
  )();
  final list = kernel.lookupFunction<_EnumC, _EnumDart>(
    'K32EnumProcessModules',
  );
  final nameOf = kernel.lookupFunction<_NameC, _NameDart>(
    'K32GetModuleBaseNameW',
  );
  return using((arena) {
    const max = 1024, nameLength = 260;
    final handles = arena<IntPtr>(max);
    final needed = arena<Uint32>();
    final name = arena<Uint16>(nameLength).cast<Utf16>();
    if (list(process, handles, max * sizeOf<IntPtr>(), needed) == 0) {
      return const <String, String>{};
    }
    final found = needed.value ~/ sizeOf<IntPtr>();
    return {
      for (var i = 0; i < found && i < max; i++)
        if (nameOf(process, handles[i], name, nameLength) case final n
            when n > 0)
          // A module's handle is its base address.
          name.toDartString(length: n): '0x${handles[i].toRadixString(16)}',
    };
  });
}

/// The base address of the app's own compiled Dart code (`data/app.so`),
/// from the header of a stack trace; null in debug builds.
String? dartCodeBase(StackTrace trace) {
  final base = RegExp(r'isolate_dso_base(?:=|: )([0-9a-f]+)')
      .firstMatch(trace.toString())
      ?.group(1);
  return base == null ? null : '0x$base';
}
