#include "options.h"
#include <getopt.h>

static int
severity (const char *value)
{
  const char *names[] = {"DEBUG", "INFO", "WARN", "ERROR", "CRITICAL"};
  for (int i = DEBUG; i <= CRITICAL; ++i)
    if (!strcasecmp (value, names[i]))
      return i;
  return -1;
}

int
main (int argc, char **argv)
{
  const char *msg = NULL, *path = NULL;
  int level = INFO, driver = TEXT, format = TEXT, opt;
  while ((opt = getopt (argc, argv, "m:l:d:f:p:h")) != -1)
    switch (opt)
      {
      case 'm': msg = optarg; break;
      case 'l': level = severity (optarg); break;
      case 'd': driver = output_type (optarg); break;
      case 'f': format = output_type (optarg); break;
      case 'p': path = optarg; break;
      case 'h':
        puts ("mysyslog-client -m MSG -p PATH [-l DEBUG|INFO|WARN|ERROR|CRITICAL]"
              " [-d text|json -f text|json]");
        return 0;
      default: return 2;
      }
  if (optind != argc || !msg || !path || !*path || level < 0
      || driver < 0 || driver != format)
    {
      fputs ("Invalid arguments. See mysyslog-client -h\n", stderr);
      return 2;
    }
  if (mysyslog (msg, level, driver, format, path))
    {
      perror ("mysyslog");
      return 1;
    }
  return 0;
}
