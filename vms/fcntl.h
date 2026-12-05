/* vms/fcntl.h - Definitions for assisting GNULIB on OpenVMS

   Copyright (C) 2017-2019,2026 Free Software Foundation, Inc.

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

#ifndef VMS_FCNTL_H
#define VMS_FCNTL_H
#include <vms_fake_path/fcntl.h>

#ifndef AT_FDCWD
#define AT_FDCWD -100 /* Use current default directory for "at" variants */
#endif

#ifndef AT_EACCESS
#define AT_EACCESS 0x200  /* Test access permitted for effective IDs,
                             not real IDs. */
#endif

#ifndef AT_SYMLINK_NOFOLLOW
#define AT_SYMLINK_NOFOLLOW 0x100 /* Do not follow symbolic links */
#endif

#ifndef AT_SYMLINK_FOLLOW
#define AT_SYMLINK_FOLLOW 0x400 /* Follow symbolic links */
#endif

#ifndef AT_REMOVEDIR
#define AT_REMOVEDIR  0x200  /* Remove directory instead of file */
#endif

int
vms_open (const char * file_spec, int flags, ...);
#ifdef open
#undef open
#endif
#define open vms_open

int
vms_creat (const char * file_spec, mode_t mode, ...);
#ifdef open
#undef open
#endif
#define creat vms_creat

#endif /* VMS_FCNTL_H */

