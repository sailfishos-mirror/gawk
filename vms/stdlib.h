/* vms/stdlib.h - Definitions for assisting GNULIB on OpenVMS

   Copyright (C) 2017-2026 Free Software Foundation, Inc.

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

#ifndef VMS_STDLIB_H
#define VMS_STDLIB_H

#if __INITIAL_POINTER_SIZE == 64
#pragma pointer_size save
#pragma pointer_size 32
#endif

#ifndef VMS_PTR32_TYPEDEF
#define VMS_PTR32_TYPEDEF

typedef char * char_ptr32;
typedef unsigned long * long_ptr32;
typedef void * void_ptr32;

#endif

#if __INITIAL_POINTER_SIZE == 64
#pragma pointer_size restore
#endif


#include <vms_fake_path/errno.h>
#include <vms_fake_path/stdlib.h>

static void *
vms_calloc (size_t nmemb, size_t size)
{
    if (((nmemb * size) / size) != nmemb)
      {
        errno = ENOMEM;
        return NULL;
      }
    return calloc(nmemb, size);
}
#define calloc(memb, size) vms_calloc (memb, size)

#if __INITIAL_POINTER_SIZE == 64
#pragma pointer_size save
#pragma pointer_size 32

void *
_calloc32 (size_t, size_t);
static void *

vms_calloc32 (size_t nmemb, size_t size)
{
    if (((nmemb * size) / size) != nmemb)
      {
        errno = ENOMEM;
        return NULL;
      }
    return _calloc32(nmemb, size);
}
#define calloc32(memb, size) vms_calloc32 (memb, size)

#pragma pointer_size restore

#else
#define calloc32(memb, size) vms_calloc (memb, size)
#endif

static void *
vms_malloc (size_t size)
{
    if (size == 0)
      {
        errno = EINVAL;
        return NULL;
      }
    return malloc(size);
}
#define malloc(size) vms_malloc (size)

/* string.h defines a malloc32 macro which we have to replace */
#ifdef malloc32
#undef malloc32
#endif

#if __INITIAL_POINTER_SIZE == 64
#pragma pointer_size save
#pragma pointer_size 32

void *
_malloc32 (size_t);
void *
_realloc32 (void *, size_t);
#ifndef realloc32
#define realloc32 _realloc32
#endif

static void *
vms_malloc32 (size_t size)
{
    if (size == 0)
      {
        errno = EINVAL;
        return NULL;
      }
    return _malloc32(size);
}

#define malloc32(size) vms_malloc32 (size)

#pragma pointer_size restore

#else
#ifndef realloc32
#define realloc32 realloc
#endif

#define malloc32 vms_malloc
#endif

char *decc$strchr  (const char *__s, int __c);

static int vms_putenv (const char_ptr32 string)
{
   char * esign;
   esign = decc$strchr(string, '=');

   if (esign == NULL)
     {
       unsetenv(string);
       return 0;
     }
   else
       return putenv(string);
}
#define putenv(string) vms_putenv (string)

static void *
vms_realloc (void * ptr, size_t size)
{
    if (ptr == NULL && size == 0)
      {
        errno = ENOMEM;
        return NULL;
      }
    return realloc(ptr, size);
}
#define realloc(ptr, size) vms_realloc (ptr, size)

#if 0 /* future wrappers to enable better compatibility */
char *
vms_realpath (const char * restrict file_spec,
              char * restrict buffer);

#define realpath(file_spec, buffer) vms_realpath (file_spec, buffer)
#endif

static int
vms_setenv (const char *envname, const char *envval, int overwrite)
{

    if ((envname == NULL) || (envval == NULL))
      {
        errno = EFAULT;
        return -1;
      }

    if (envname[0] == 0)
      {
        errno = EINVAL;
        return -1;
      }

    if ((envname[0] == '=') && (envname[1] == 0))
      {
        errno = EINVAL;
        return -1;
      }

    return setenv (envname, envval, overwrite);
}

int
decc$unsetenv(const char * name);

static int
vms_unsetenv (const char * name)
{
    if (name == NULL)
      {
        errno = EACCES;
        return -1;
      }
    if (name[0] == 0)
      {
        errno = EINVAL;
        return -1;
      }
    else
      {
         char * equals;
         equals = decc$strchr (name, '=');
         if (equals != NULL)
           {
             errno = EINVAL;
             return -1;
           }
      }
    return decc$unsetenv (name);
}

#define unsetenv(name) vms_unsetenv (name)

#endif /* VMS_STDLIB_H */
