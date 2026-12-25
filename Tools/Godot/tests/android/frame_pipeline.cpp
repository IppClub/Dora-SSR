// Copyright (c) 2026 Dora SSR contributors. MIT license (see repository LICENSE).
#include "Source/Godot/GodotFrameRing.h"
#include <cassert>
#include <deque>

int main() {
    using Ring = Dora::GodotFrameRing;
    for (unsigned count = 2; count <= DORA_GODOT_MAX_BUFFERS; ++count) {
        Ring ring;
        assert(ring.configure(count) && ring.seed(0, 1));
        std::deque<Ring::Reservation> jobs;
        uint64_t sequence = 1, last[DORA_GODOT_MAX_BUFFERS]{};
        unsigned current = 0;
        for (uint64_t frame = 1; frame <= 100000; ++frame) {
            // Alternate normal completion, a delayed callback and a retry.
            if (!jobs.empty() && frame % 7 != 0) {
                const auto head = jobs.front();
                jobs.pop_front();
                if (frame % 13 == 0) {
                    assert(ring.defer(head));
                } else {
                    assert(!ring.publish(head, sequence));
                    assert(ring.publish(head, ++sequence));
                    current = head.slot;
                }
                assert(!ring.defer(head));
            }
            auto read = ring.read(frame);
            assert(read && read->slot == current && read->sequence == sequence);
            last[current] = frame;
            while (auto job = ring.reserve(true)) {
                assert(job->slot != current && job->last_read == last[job->slot]);
                assert(jobs.empty() || jobs.front().slot != job->slot);
                jobs.push_back(*job);
                assert(jobs.size() <= 2);
            }
            assert(jobs.size() == (count == 2 ? 1u : 2u));
            assert(!ring.reserve());
            if (jobs.size() > 1) {
                assert(!ring.publish(jobs.back(), sequence + 1));
                assert(!ring.defer(jobs.back()));
            }
        }
        ring.close();
        assert(!ring.reserve(true));
        assert(ring.configure(count) && ring.seed(0, 1));
        auto first = ring.reserve();
        assert(first && !ring.reserve());
        for (const auto &stale : jobs) assert(!ring.publish(stale, 2));
        assert(ring.publish(*first, 2));
    }
}
