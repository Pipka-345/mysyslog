#include "mysyslog.h"
#include <strings.h>

static int
output_type (const char *value)
{
  if (!strcasecmp (value, "text"))
    return TEXT;
  if (!strcasecmp (value, "json"))
    return JSON;
  return -1;
}
