#include "mysyslog.h"

/* Escape control bytes while preserving UTF-8.  */
static void
quote (FILE *file, const char *str)
{
  fputc ('"', file);
  for (; *str; ++str)
    {
      unsigned char c = *str;
      if (c < 32)
        fprintf (file, "\\u%04x", (unsigned) c);
      else
        {
          if (c == '"' || c == '\\')
            fputc ('\\', file);
          fputc (c, file);
        }
    }
  fputc ('"', file);
}

int
render (FILE *file, time_t now, const char *level, const char *process,
        const char *msg)
{
  fprintf (file, "{\"timestamp\":%lld,\"log_level\":\"%s\",\"process\":",
           (long long) now, level);
  quote (file, process);
  fputs (",\"message\":", file);
  quote (file, msg);
  fputs ("}\n", file);
  return ferror (file) ? -1 : 0;
}
