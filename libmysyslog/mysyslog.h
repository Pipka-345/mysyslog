#ifndef MYSYSLOG_H
#define MYSYSLOG_H
#include <stdio.h>
#include <time.h>

enum severity { DEBUG, INFO, WARN, ERROR, CRITICAL };
enum output_type { TEXT, JSON };

int mysyslog (const char *msg, int level, int driver, int format,
              const char *path);
typedef int renderer (FILE *, time_t, const char *, const char *, const char *);
renderer render;
#endif
