/* vms/fp.h - Definitions for assisting GNULIB on OpenVMS (gawk special)

   Copyright (C) 2026 Free Software Foundation, Inc.

   This program is free software: you can redistribute it and/or modify it
   under the terms of the GNU Lesser General Public License as published
   by the Free Software Foundation; either version 3 of the License, or
   (at your option) any later version.

   This program is distributed in the hope that it will be useful,
   but WITHOUT ANY WARRANTY; without even the implied warranty of
   MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
   Lesser General Public License for more details.

   You should have received a copy of the GNU Lesser General Public License
   along with this program.  If not, see <http://www.gnu.org/licenses/>.  */

/* Written by John Malmberg */

#ifndef VMS_FP_H
#define VMS_FP_H

#include <vms_fake_path/fp.h>

/* VMS supplied isnan() has issues in its implementation.
   If the macro is not defined, Gawk will supply a working replacement.
*/
#ifdef isnan
#undef isnan
#endif

#endif /* VMS_STDIO_H */
