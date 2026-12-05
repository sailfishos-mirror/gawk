/* vms/limits.h - Definitions for assisting GNULIB on OpenVMS

   Copyright (C) 2017-2021,2026 Free Software Foundation, Inc.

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

#ifndef VMS_LIMITS_H
#define VMS_LIMITS_H

#include <vms_fake_path/limits.h>

#ifndef ULONG_WIDTH
#define ULONG_WIDTH 32
#endif

#ifndef __VAX
#  undef PATH_MAX
#  define PATH_MAX 4096
#  undef NAME_MAX
#  define NAME_MAX 4095
#  ifndef ULLONG_MAX
#  define ULLONG_MAX __UINT64_MAX
#  endif
#endif

#ifndef __INT16_MAX
#define __INT16_MAX 32767
#endif

#endif /* VMS_LIMITS_H */
