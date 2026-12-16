#include "mysyslog.h"
#include <dlfcn.h>
#include <errno.h>
#include <stdlib.h>

int
mysyslog (const char *msg, int level, int driver, int format, const char *path)
{
  static const char *const levels[] = {"DEBUG", "INFO", "WARN", "ERROR", "CRITICAL"};
  static const char *const plugins[] = {"libmysyslog-text.so", "libmysyslog-json.so"};
  if (!msg || !path || !*path || level < DEBUG || level > CRITICAL
      || driver < TEXT || driver > JSON || driver != format)
    {
      errno = EINVAL;
      return -1;
    }

  void *handle = dlopen (plugins[driver], RTLD_NOW | RTLD_LOCAL);
  if (!handle)
    {
      fprintf (stderr, "%s\n", dlerror ());
      errno = ENOENT;
      return -1;
    }

  renderer *write_line = (renderer *) dlsym (handle, "render");
  int result = -1;
  if (!write_line)
    {
      fprintf (stderr, "%s\n", dlerror ());
      errno = ENOSYS;
    }
  else
    {
      FILE *file = fopen (path, "a");
      if (file)
        {
          result = write_line (file, time (NULL), levels[level],
                               program_invocation_short_name, msg);
          if (fclose (file))
            result = -1;
        }
    }
  int saved = errno;
  dlclose (handle);
  errno = saved;
  return result;
}
