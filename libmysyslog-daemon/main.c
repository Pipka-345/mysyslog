#include "options.h"
#include <signal.h>
#include <string.h>
#include <errno.h>

struct settings
{
  char path[4096];
  int driver;
  int format;
};

static int
load (const char *name, struct settings *current)
{
  FILE *file = fopen (name, "r");
  if (!file)
    return -1;
  struct settings next = { "", -1, -1 };
  char line[4200];
  int valid = 1;
  while (fgets (line, sizeof line, file))
    {
      line[strcspn (line, "\r\n")] = 0;
      if (!*line || *line == '#')
        continue;
      if (!strncmp (line, "path=/", 6) && strlen (line + 5) < sizeof next.path)
        strcpy (next.path, line + 5);
      else if (!strncmp (line, "driver=", 7))
        next.driver = output_type (line + 7);
      else if (!strncmp (line, "format=", 7))
        next.format = output_type (line + 7);
      else
        valid = 0;
    }
  valid = valid && !ferror (file) && next.path[0] && next.driver >= 0
          && next.driver == next.format;
  fclose (file);
  if (!valid)
    {
      errno = EINVAL;
      return -1;
    }
  *current = next;
  return 0;
}

int
main (int argc, char **argv)
{
  if (argc > 2)
    return 2;
  const char *name = argc == 2 ? argv[1] : "/etc/mysyslog/mysyslog.cfg";
  struct settings cfg;
  sigset_t set;
  sigemptyset (&set);
  sigaddset (&set, SIGINT);
  sigaddset (&set, SIGTERM);
  sigaddset (&set, SIGHUP);
  if (sigprocmask (SIG_BLOCK, &set, NULL) || load (name, &cfg))
    {
      perror (name);
      return 1;
    }

  for (int level = DEBUG; ; level = (level + 1) % (CRITICAL + 1))
    {
      if (mysyslog ("heartbeat", level, cfg.driver, cfg.format, cfg.path))
        perror ("mysyslog");
      struct timespec delay = { 2, 0 };
      int sig = sigtimedwait (&set, NULL, &delay);
      if (sig == SIGTERM || sig == SIGINT)
        return 0;
      if (sig == SIGHUP && load (name, &cfg))
        perror (name);
      if (sig < 0 && errno != EAGAIN && errno != EINTR)
        {
          perror ("sigtimedwait");
          return 1;
        }
    }
}
