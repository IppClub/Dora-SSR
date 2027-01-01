#pragma once
#include "GodotBridgeVulkan.h"
#include "core/templates/rid.h"

namespace DoraVulkan {
inline const DoraGodotVulkan *host = nullptr;
inline RID output;
struct QueueScope {
    QueueScope() { if (host) host->lock(); }
    ~QueueScope() { if (host) host->unlock(); }
};
}
