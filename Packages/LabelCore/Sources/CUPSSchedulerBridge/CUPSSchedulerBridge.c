#include "CUPSSchedulerBridge.h"
#include <cups/cups.h>
#include <stdio.h>
#include <string.h>

static http_t *connect_local(const char *socket_path) {
  if (!socket_path || socket_path[0] != '/') return NULL;
  http_t *http = httpConnect2(socket_path, 0, NULL, AF_UNSPEC, HTTP_ENCRYPTION_IF_REQUESTED, 1, 10000, NULL);
  if (http) httpSetTimeout(http, 10.0, NULL, NULL);
  return http;
}

static void copy_string(ipp_t *response, const char *name, ipp_tag_t tag, char *output, size_t size) {
  ipp_attribute_t *attribute = ippFindAttribute(response, name, tag);
  const char *value = attribute && ippGetCount(attribute) == 1 ? ippGetString(attribute, 0, NULL) : NULL;
  if (value && strlen(value) < size) memcpy(output, value, strlen(value) + 1);
}

int label_scheduler_read_queue(const char *socket_path, const char *queue, const char *token_name,
                               label_scheduler_queue_state *state) {
  if (!queue || !token_name || !state) return -1;
  memset(state, 0, sizeof(*state));
  state->accepting_jobs = -1;
  state->outstanding_jobs = -1;

  char uri[HTTP_MAX_URI];
  if (httpAssembleURIf(HTTP_URI_CODING_ALL, uri, sizeof(uri), "ipp", NULL, "localhost", 0,
                       "/printers/%s", queue) != HTTP_URI_STATUS_OK) return -1;
  http_t *http = connect_local(socket_path);
  if (!http) return -1;

  const char *requested[] = {"printer-name", "device-uri", "printer-is-accepting-jobs", "queued-job-count", token_name};
  ipp_t *request = ippNewRequest(IPP_OP_GET_PRINTER_ATTRIBUTES);
  ippAddString(request, IPP_TAG_OPERATION, IPP_TAG_URI, "printer-uri", NULL, uri);
  ippAddStrings(request, IPP_TAG_OPERATION, IPP_TAG_KEYWORD, "requested-attributes",
                (int)(sizeof(requested) / sizeof(requested[0])), NULL, requested);
  ipp_t *response = cupsDoRequest(http, request, "/");

  int result = -1;
  if (response) {
    ipp_status_t status = ippGetStatusCode(response);
    if (status == IPP_STATUS_ERROR_NOT_FOUND) {
      result = 0;
    } else if (status == IPP_STATUS_OK || status == IPP_STATUS_OK_IGNORED_OR_SUBSTITUTED) {
      // The answer must be about this queue; a name can differ only in case.
      ipp_attribute_t *name = ippFindAttribute(response, "printer-name", IPP_TAG_NAME);
      const char *value = name ? ippGetString(name, 0, NULL) : NULL;
      if (value && strcmp(value, queue) == 0) {
        result = 1;
        copy_string(response, "device-uri", IPP_TAG_URI, state->device_uri, sizeof(state->device_uri));
        copy_string(response, token_name, IPP_TAG_ZERO, state->token, sizeof(state->token));
        ipp_attribute_t *accepting = ippFindAttribute(response, "printer-is-accepting-jobs", IPP_TAG_BOOLEAN);
        if (accepting) state->accepting_jobs = ippGetBoolean(accepting, 0) ? 1 : 0;
        ipp_attribute_t *jobs = ippFindAttribute(response, "queued-job-count", IPP_TAG_INTEGER);
        if (jobs) state->outstanding_jobs = ippGetInteger(jobs, 0);
      }
    }
    ippDelete(response);
  }
  httpClose(http);
  return result;
}

int label_scheduler_read_description(const char *socket_path, const char *queue, int descriptor) {
  if (!queue || descriptor < 0) return -1;
  char resource[HTTP_MAX_URI];
  int length = snprintf(resource, sizeof(resource), "/printers/%s.ppd", queue);
  if (length < 0 || (size_t)length >= sizeof(resource)) return -1;
  http_t *http = connect_local(socket_path);
  if (!http) return -1;
  http_status_t status = cupsGetFd(http, resource, descriptor);
  httpClose(http);
  if (status == HTTP_STATUS_OK) return 1;
  return status == HTTP_STATUS_NOT_FOUND ? 0 : -1;
}
