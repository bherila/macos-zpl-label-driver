#ifndef LABEL_CUPS_SCHEDULER_BRIDGE_H
#define LABEL_CUPS_SCHEDULER_BRIDGE_H

#include <stddef.h>

// Reads only. Each function connects to the scheduler at SOCKET_PATH, a local
// Unix-domain socket, ignoring CUPS_SERVER and client.conf.
//
// Every result is 1 for present, 0 only when the scheduler itself said that the
// queue does not exist, and -1 for anything else.

typedef struct {
  char device_uri[1024];  // Empty when it was not reported or did not fit.
  char token[128];        // The default option TOKEN_NAME; empty likewise.
  int accepting_jobs;     // 1, 0, or -1 when not reported.
  int outstanding_jobs;   // Pending, held, stopped and printing; -1 when not reported.
} label_scheduler_queue_state;

int label_scheduler_read_queue(const char *socket_path, const char *queue, const char *token_name,
                               label_scheduler_queue_state *state);

// Writes the queue's printer description to DESCRIPTOR.
int label_scheduler_read_description(const char *socket_path, const char *queue, int descriptor);

#endif
