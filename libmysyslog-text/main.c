#include "mysyslog.h"
#include <stdlib.h>
#include <string.h>

int
render (FILE *file, time_t now, const char *level, const char *process,
        const char *msg)
{
  char *line = strdup (msg);
  if (!line)
    return -1;
  for (char *p = line; *p; ++p)
    if (*p == '\n' || *p == '\r')
      *p = ' ';
  int n = fprintf (file, "%lld %s %s %s\n", (long long) now, level, process, line);
  free (line);
  return n < 0 ? -1 : 0;
}
