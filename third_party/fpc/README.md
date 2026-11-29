# Free Pascal compatibility adapter

`FBConnectionCompat.pas` adapts the field type mapping and `AddFieldDefs`
implementation from Free Pascal 3.2.2 `packages/fcl-db/src/sqldb/interbase/ibconnection.pp`.
Original authors: the Free Pascal fcl-db contributors.
The code is licensed under the modified LGPL with the Free Pascal linking exception.
The original license and exception are included in this directory.

FBConsole modification: the scratch buffer passed to `isc_blob_lookup_desc`
is enlarged to accommodate Firebird 4 metadata names. This avoids stack corruption
without converting or truncating the BLOB value. The adapter is used on all platforms.
