/* vms/time.h - Definitions for assisting GNULIB on OpenVMS

   Copyright (C) 2017,2026 Free Software Foundation, Inc.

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

#ifndef VMS_TIME_H
#define VMS_TIME_H

/* For now need to hide strftime and use GNU version */
#define strftime hide_strftime
#include <vms_fake_path/time.h>
#undef strftime

#include <vms_fake_path/errno.h>

#if __CRTL_VER < 70320000
#ifndef VMS_TIMESPEC_ST
#define VMS_TIMESPEC_ST
   struct timespec {
       unsigned long tv_sec; /* seconds */
       long tv_nsec;         /* nanoseconds */
   };
#endif
#endif

#ifdef __ia64__
/* On IA64, nanosleep can fail if rmdly is NULL or return up to
   100 nanoseconds (1 VMS tick) early with an error. */
static int
vms_fake_nanosleep(const struct timespec *rqdly, struct timespec *rmdly)
{
    int result;
    struct timespec mtime1, mtime2;
    int saved_errno;

    /* DECC header for nanosleep is wrong so needs a cast */
    result = nanosleep((struct timespec *)rqdly, &mtime1);
    if (result == 0)
        return 0;

    saved_errno = errno;

    /* On IA64 it can return up to 100 nanoseconds early with an error. */
    if ((mtime1.tv_sec == 0) && (mtime1.tv_nsec <= 100)) {
        mtime1.tv_nsec += 100;
        result = nanosleep(&mtime1, &mtime2);
        if (result == 0)
            return 0;
        saved_errno = errno;
        if ((mtime2.tv_sec == 0) && (mtime2.tv_nsec <= 100))
            return 0;
        if (rmdly != NULL)
            *rmdly = mtime2;
    } else if (rmdly != NULL) {
        *rmdly = mtime1;
    }

    errno = saved_errno;
    return result;
}
#define nanosleep(x, y) vms_fake_nanosleep(x, y)
#endif

#if defined(__VAX) || (__CRTL_VER < 70320000)
static int
vax_nanosleep(struct timespec *a, struct timespec *b)
{
   b->tv_sec = a->tv_sec;
   b->tv_nsec = a->tv_nsec;
   errno = ENOSYS;
   return -1;
}
#define nanosleep vax_nanosleep
#endif

/* special for gawk */
extern size_t gnu_strftime(char *,size_t,const char *,const struct tm *);
#define strftime gnu_strftime

#endif /* VMS_TIME_H */
