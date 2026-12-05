/* vms/unistd.h - Definitions for assisting GNULIB on OpenVMS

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

#ifndef VMS_UNISTD_H
#define VMS_UNISTD_H

/* getopt in the CRTL stdio.h/unistd.h does not work the way that GNU
   wants it to, so need to hide the definitions.
   This is a bit messy because the definitions are exposed in two
   VMS-provided header files.
*/
#ifdef getopt
#undef getopt
#endif
#ifdef opterr
#undef opterr
#endif
#ifdef optind
#undef optind
#endif
#ifdef optopt
#undef optopt
#endif
#define getopt hide_getopt
#define opterr hide_opterr
#define optind hide_optind
#define optopt hide_optopt

#include <vms_fake_path/unistd.h>

/* Clear the macro that hid getopt */
#undef getopt
#undef opterr
#undef optind
#undef optopt
#define getopt gnu_getopt
#define opterr gnu_opterr
#define optind gnu_optind
#define optopt gnu_optopt

#define isatty(fd) ((isatty)(fd) > 0 ? 1 : 0)

#if 0 /* future wrappers to enable better compatibility */
int
vms_access (const char *file_spec, int mode);
#define access(file_spec, mode) vms_access (file_spec, mode)

char *
vms_getcwd (char * buffer, size_t size);
#define getcwd(buffer, size) vms_getcwd (buffer, size)

int
vms_chdir (const char * path);
#define chdir(path) vms_chdir(path)

int
vms_close (int fd);
#define close(fd) vms_close (fd)

ssize_t
vms_readlink (const char * file_spec,
              char * buffer,
              size_t buffer_size);
#define readlink(file, buf, buflen) vms_readlink (file, buf, buflen)
int
vms_symlink (const char * link_contents,
             const char * link_name);
#define symlink(lc, ln) vms_symlink (lc, ln)

int
vms_rmdir (const char * path);
#define rmdir(path) vms_rmdir (path)

int vms_unlink (const char * path);
#define unlink(path) vms_unlink (path)
#endif /* future */

#endif /* VMS_UNISTD_H */

