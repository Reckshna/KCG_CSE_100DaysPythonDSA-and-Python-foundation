"""Parallel computing in Python | 100 Days of Python & DSA
Hemamalini Nithyanandam
Run with Python 3.10+ using the standard library. No input files required.
Run the complete file so spawned processes can import their worker functions.
"""
import multiprocessing


def main():

    # Parallel computing in Python
    # 100 Days of Python & DSA  ·  KCG CSE  ·  Hemamalini Nithyanandam
    #
    # 01 · Can four workers finish four jobs four times faster?
    #
    # Imagine a college portal that checks four submissions. Each check needs three seconds of
    # independent calculation. One worker needs twelve seconds. Four available cores could
    # ideally finish in three seconds. But someone must still start the workers, hand out data
    # and collect answers. If one job takes longer, everyone waits for it.
    #
    # Parallel computing means carrying out multiple calculations at the same instant. A task is
    # one unit of work. A worker is a thread or process that performs tasks. A CPU core is
    # hardware that can execute instructions.

    # Four equal jobs   /   An ideal schedule. Each coloured block takes 3 seconds. The ideal
    # schedule assumes no overhead.

    # Run the whole script with Python 3.10 or newer. The process labs require permission
    # to start child processes and write a temporary module. No third-party packages are needed.
    # The companion notebook contains the schedule diagrams.

    # | Session | Sections | Outcome |
    # |---|---|---|
    # | 1 | 01–05 | Identify work that can overlap |
    # | 2 | 06–08 | Use threads, futures and asynchronous tasks |
    # | 3 | 09–13 | Run CPU tasks in processes and measure speedup |
    # | 4 | 14–18 | Protect shared state and handle failures |
    # | 5 | 19–23 | Apply parallel patterns to DSA problems |
    # | 6 | 24–27 | Build and test a student assessment analyser |
    #
    # Timing results will vary by computer.
    #
    # 02 · Concurrency and parallelism
    #
    # Concurrency means multiple tasks make progress during overlapping periods. A single cook
    # can start rice, cut vegetables while it boils, then return to the rice. With two cooks
    # cutting vegetables at the same time, the cutting happens in parallel. A program can do
    # both.

    # Read left to right   /   Same work, different schedules. Switching between two CPU tasks on
    # one core still uses 8 time units.

    # CPU-bound work spends most of its time calculating. Examples include a Python loop testing
    # divisors or computing scores. I/O-bound work spends most of its time waiting for input or
    # output, such as a file read or a database response. Measure first. One program can have
    # both kinds of work.
    #
    # 03 · Threads, processes and the GIL
    #
    # A process has its own address space. Threads inside that process share Python objects. Each
    # thread has its own call stack. Separate processes can communicate through serialized
    # messages or explicitly shared memory.
    #
    # On a typical GIL-enabled CPython build, the Global Interpreter Lock lets one thread in an
    # interpreter execute Python bytecode at a time. Threads can overlap waits, and some native
    # numerical routines release the GIL. Free-threaded builds can behave differently. A lock
    # inside the interpreter does not make a multi-step update to your application data safe.

    # Where do the results live?. A normal list passed to a spawned process is reconstructed in
    # that process.

    import os
    import sys
    import time
    from time import perf_counter

    print('Python', sys.version.split()[0])
    print('Logical CPUs reported by the OS', os.cpu_count())
    gil_probe = getattr(sys, '_is_gil_enabled', None)
    print('GIL enabled?', gil_probe() if gil_probe else 'Runtime probe unavailable')
    WORKERS = 2

    # The reported logical CPU count can exceed the capacity available to a notebook. A virtual
    # machine or container may restrict actual CPU time. Two workers keep the examples small.
    #
    # 04 · Establish a sequential baseline
    #
    # Use a simulated portal request to make waiting visible. time.sleep pauses the calling
    # thread. It models waiting, without performing any network request. The task returns a label
    # so we can verify that every approach produces the same results.

    requests = [('A', 0.12), ('B', 0.04), ('C', 0.08), ('D', 0.04)]

    def fetch(job):
        label, delay = job
        time.sleep(delay)
        return label + ' ready'

    def timed(function, *args):
        start = perf_counter()
        answer = function(*args)
        return answer, perf_counter() - start

    def sequential(jobs):
        return [fetch(job) for job in jobs]

    expected, serial_time = timed(sequential, requests)
    print(expected)
    print(f'Sequential elapsed time {serial_time:.3f} s')

    # *args collects positional arguments. The call function(*args) unpacks them again.
    # perf_counter() measures elapsed time, including waits. The four delays sum to 0.28 seconds.
    # Scheduling overhead may increase the measured result.
    #
    # 05 · Predict the two-worker schedule
    #
    # The first worker handles A for 120 milliseconds. The second finishes B at 40 milliseconds
    # and can start C immediately. At roughly 120 milliseconds either worker can take D. The
    # predicted makespan, or time until all tasks finish, is 160 milliseconds.

    # Waiting tasks   /   Each unit represents 40 ms. A free worker can start the next queued
    # task. The exact assignment may vary.

    print('\n06 · ThreadPoolExecutor')

    # 06 · ThreadPoolExecutor
    #
    # A pool keeps a limited number of workers available for a sequence of jobs. map applies the
    # same function to each input and yields results in input order. list collects those results
    # before the timer stops. The with block shuts down the pool and waits for work to finish.

    from concurrent.futures import ThreadPoolExecutor, as_completed

    def threaded(jobs, workers):
        with ThreadPoolExecutor(max_workers=workers) as pool:
            return list(pool.map(fetch, jobs))

    answers, thread_time = timed(threaded, requests, WORKERS)
    assert answers == expected
    print(answers)
    print(f'Threaded time {thread_time:.3f} s')
    print(f'Observed speedup {serial_time / thread_time:.2f}x')

    # Pass fetch as a function object. Writing fetch(job) evaluates the function immediately in
    # the caller. A thread pool is useful when existing code blocks while waiting.
    #
    # 07 · Futures and completion order
    #
    # A future is a handle to a result that may still be pending. submit returns a future.
    # future.result() retrieves the value or raises the worker’s exception. With as_completed,
    # the main thread processes available results without waiting for the first submitted task.

    with ThreadPoolExecutor(max_workers=2) as pool:
        labels = {pool.submit(fetch, job): job[0] for job in requests}
        completed = {}
        for future in as_completed(labels):
            label = labels[future]
            completed[label] = future.result()
            print('Received', label)

    ordered = [completed[label] for label, delay in requests]
    assert ordered == expected
    print('Restored order', ordered)

    # The dictionary maps each future to its original label. This example assumes unique labels.
    # For repeated labels store input indices using enumerate. Calling result() immediately after
    # each submission inside the submission loop would serialize the jobs.
    #
    # 08 · Asyncio and cooperative scheduling
    #
    # An event loop runs a coroutine until it yields control, often at an await. While one
    # coroutine waits, another can run. A semaphore limits how many requests may enter a region
    # at once. This keeps pressure on a service under control.

    # One event loop   /   Waiting overlaps. Only one coroutine runs Python code on this loop at
    # an instant.

    import asyncio

    async def async_batch(jobs, limit):
        gate = asyncio.Semaphore(limit)

        async def get_one(job):
            async with gate:
                label, delay = job
                await asyncio.sleep(delay)
                return label + ' ready'

        return await asyncio.gather(*(get_one(job) for job in jobs))

    start = perf_counter()
    async_results = asyncio.run(async_batch(requests, 2))
    print(async_results, round(perf_counter() - start, 3), 'seconds')
    assert async_results == expected

    # async def defines a coroutine function. gather schedules the supplied coroutines and
    # returns their values in input order. Jupyter already runs an event loop, so use top-level
    # await. In a regular Python script use asyncio.run(async_batch(requests, 2)) at the entry
    # point. A blocking time.sleep inside the coroutine would stall the event loop. For a
    # blocking I/O function, consider await asyncio.to_thread(fetch, job).
    #
    # 09 · Prepare importable process workers
    #
    # A spawned worker starts a fresh interpreter. It needs to import the function it will run. A
    # function defined only in an interactive cell may be unavailable there. The next section
    # creates a temporary Python module with top-level functions. A unique name prevents
    # accidental reuse of an older version. Keep this section’s source and setup together.
    #
    # The first task counts primes in a half-open interval [lo, hi). A divisor greater than the
    # square root has a matching smaller divisor. Checking through isqrt(n) therefore suffices.
    # Other functions support the later labs.

    from pathlib import Path
    from tempfile import TemporaryDirectory
    from importlib import import_module
    from uuid import uuid4
    from concurrent.futures import ProcessPoolExecutor
    import multiprocessing as mp

    worker_source = '''
from math import isqrt
from collections import Counter

def is_prime(n):
    if n < 2:
        return False
    for d in range(2, isqrt(n) + 1):
        if n % d == 0:
            return False
    return True

def count_primes(bounds):
    lo, hi = bounds
    return sum(is_prime(n) for n in range(lo, hi))

def edit_copy(values):
    values.append(99)
    return values

def histogram(words):
    return Counter(words)

def block_summary(values):
    return sum(values), len(values)

def assess(rows):
    scores = [sum(row) for row in rows]
    return len(scores), sum(scores), max(scores, default=None), sum(s >= 60 for s in scores)
'''

    def load_workers():
        folder = TemporaryDirectory()
        name = 'course_workers_' + uuid4().hex
        path = Path(folder.name) / (name + '.py')
        path.write_text(worker_source, encoding='utf-8')
        sys.path.insert(0, folder.name)
        return folder, import_module(name)

    folder, workers = load_workers()

    def process_pool(size=2):
        return ProcessPoolExecutor(max_workers=size, mp_context=mp.get_context('spawn'))

    assert workers.is_prime(29) and not workers.is_prime(1)
    print('Worker module ready')

    # Moving to a .py project. Place the functions in an importable file such as workers.py. In
    # the driver script, create pools inside a function called under if __name__ == '__main__':.
    # This prevents a spawned interpreter from recursively creating more pools while importing
    # the driver. Pass ordinary data and importable functions. Avoid lambdas, open file handles
    # and notebook-local closures in process tasks.
    #
    # 10 · ProcessPoolExecutor and memory isolation
    #
    # Python serializes a normal task argument, sends it to a worker, and reconstructs the
    # returned result. A child changing a received list leaves the original list unchanged.

    original = [10, 20]
    with process_pool(1) as pool:
        changed = pool.submit(workers.edit_copy, original).result()
    print('Original', original, 'Returned', changed)
    assert original == [10, 20] and changed == [10, 20, 99]

    # Large copied inputs may cost more to transfer than to process. For numerical workloads,
    # alternatives include shared memory buffers or memory-mapped arrays. These require explicit
    # coordination and cleanup.
    #
    # 11 · Divide an interval without gaps
    #
    # Cut a range into consecutive half-open pieces. If ten numbers are split three ways, integer
    # division gives three each and one extra. Assign the extra item to the first piece. Adjacent
    # boundaries touch without counting an item twice.

    # Partition [0, 10) across three tasks. The right boundary belongs to the next block. The
    # last boundary is excluded.

    def partition(lo, hi, parts):
        if parts < 1 or hi < lo:
            raise ValueError('Use a positive part count and an ordered interval')
        width, extra = divmod(hi - lo, parts)
        result = []
        for i in range(parts):
            end = lo + width + int(i < extra)
            if end > lo:
                result.append((lo, end))
            lo = end
        return result

    print(partition(0, 10, 3))
    bounds = partition(0, 100_000, 8)
    partial = list(map(workers.count_primes, bounds))
    with process_pool() as pool:
        parallel_counts = list(pool.map(workers.count_primes, bounds))
    print('Counts by block', parallel_counts)
    assert partial == parallel_counts
    assert sum(partial) == 9592
    print('Primes below 100,000', sum(partial))

    # divmod returns quotient and remainder. int(i < extra) converts True to 1 and False to 0. If
    # parts exceed the number of items, empty blocks are omitted. Each block produces one local
    # count, so workers never update the same counter.
    #
    # 12 · Benchmark fairly
    #
    # Run the same work with one Python loop, two threads and two processes. Measure pool
    # creation and shutdown separately from repeated work on an existing pool. Use the median of
    # three runs to reduce the influence of one slow run. Every timed call must actually consume
    # its results.

    from statistics import median

    def measure(run, expected, repeats=3):
        readings = []
        for _ in range(repeats):
            result, elapsed = timed(run)
            assert result == expected
            readings.append(elapsed)
        return median(readings)

    def cold_process_run():
        with process_pool() as pool:
            return list(pool.map(workers.count_primes, bounds))

    baseline = measure(lambda: list(map(workers.count_primes, bounds)), partial)
    cold, cold_time = timed(cold_process_run)
    assert cold == partial

    with ThreadPoolExecutor(max_workers=2) as threads, process_pool() as processes:
        def thread_run():
            return list(threads.map(workers.count_primes, bounds))
        def process_run():
            return list(processes.map(workers.count_primes, bounds))
        assert thread_run() == process_run() == partial
        t_threads = measure(thread_run, partial)
        t_process = measure(process_run, partial)

    for name, seconds in [('Serial', baseline), ('Warm threads', t_threads),
                          ('Warm processes', t_process), ('Cold processes', cold_time)]:
        print(f'{name:18} {seconds:7.4f} s   {baseline/seconds:.2f}x')

    # A ratio below 1 means a slowdown. Pool startup, operating-system scheduling, CPU quotas and
    # the size of each job all matter. The cold result is one observation. Repeat it before
    # drawing a conclusion. Change the upper bound, regenerate partial and run the experiment
    # again. Where does the extra work begin to justify the overhead?
    #
    # 13 · Speedup, efficiency and Amdahl’s law
    #
    # Speedup is sequential elapsed time divided by parallel elapsed time. Efficiency divides
    # speedup by the worker count. Suppose 20% of a fixed workload must run sequentially. With p
    # workers and ideal division, the relative time is 0.2 + 0.8/p. Even unlimited workers leave
    # the 20% serial part, so the ideal speedup approaches 5×.

    # Amdahl’s law   /   100 units of original work. Four workers take 40 units. The ideal
    # speedup is 100 ÷ 40 = 2.5×.

    def ideal_speedup(serial_fraction, p):
        if not 0 <= serial_fraction <= 1 or p < 1:
            raise ValueError('Invalid fraction or worker count')
        return 1 / (serial_fraction + (1 - serial_fraction) / p)

    for p in [1, 2, 4, 8, 16, 64]:
        speed = ideal_speedup(0.2, p)
        print(f'{p:2} workers   speedup {speed:.2f}x   efficiency {speed/p:.1%}')

    # Strong scaling keeps total work fixed while adding workers. Weak scaling grows the total
    # work so each worker has about the same amount. Amdahl’s example models strong scaling. Real
    # runs also pay for transferring data and synchronizing workers.

    print('\n14 · A race condition you can reproduce')

    # 14 · A race condition you can reproduce
    #
    # Two workers each add one to a shared score. Each reads zero before either writes. Both
    # compute one, so the second write loses an increment. A barrier is a meeting point. Each
    # participant waits until all participants arrive. We use one to force the troublesome order
    # for teaching.

    # Lost update   /   Both workers read before either writes. Either write can happen first.
    # Both writes store the same stale calculation.

    from threading import Barrier, Lock

    score = [0]
    meeting = Barrier(2, timeout=10)

    def unsafe_add():
        previous = score[0]
        meeting.wait()
        score[0] = previous + 1

    with ThreadPoolExecutor(max_workers=2) as pool:
        jobs = [pool.submit(unsafe_add) for _ in range(2)]
        for job in jobs:
            job.result()
    print('Expected 2, observed', score[0])
    assert score[0] == 1

    print('\n15 · Protect a critical section')

    # 15 · Protect a critical section
    #
    # A lock lets one thread at a time enter the protected region. Protect the entire read,
    # calculate and write sequence. Locking only the assignment would leave the stale read
    # possible. The context manager releases the lock even if an exception occurs.

    # Mutual exclusion   /   One update at a time. Keep the protected region short. A long
    # calculation under the lock serializes the workers.

    guard = Lock()
    score[0] = 0

    def safe_add():
        with guard:
            score[0] += 1

    with ThreadPoolExecutor(max_workers=2) as pool:
        jobs = [pool.submit(safe_add) for _ in range(100)]
        for job in jobs:
            job.result()
    print('Protected total', score[0])
    assert score[0] == 100

    # When possible, let workers compute private subtotals and combine them in the parent. That
    # avoids contention. A threading lock protects cooperating threads inside a process. It
    # cannot coordinate separate copies of ordinary objects in child processes.
    #
    # 16 · Producer and consumer with a bounded queue
    #
    # A producer receives submissions. Consumers validate them. A bounded queue makes the
    # producer pause if it gets too far ahead. This is backpressure. A special stop item called a
    # sentinel tells each consumer when its work is finished.

    # Work queue   /   Capacity of three waiting jobs. Conceptual snapshot. Each queued item goes
    # to one consumer.

    from queue import Queue

    def squares_pipeline(values):
        inbox = Queue(maxsize=3)
        stop = object()

        def consume():
            local = []
            while True:
                item = inbox.get()
                try:
                    if item is stop:
                        return local
                    index, value = item
                    local.append((index, value * value))
                finally:
                    inbox.task_done()

        with ThreadPoolExecutor(max_workers=2) as pool:
            futures = [pool.submit(consume) for _ in range(2)]
            for pair in enumerate(values):
                inbox.put(pair)
            for _ in futures:
                inbox.put(stop)
            inbox.join()
            pairs = [pair for f in futures for pair in f.result()]
        return [value for index, value in sorted(pairs)]

    print(squares_pipeline([4, 1, 3, 2]))
    assert squares_pipeline([]) == []

    # Each get needs a matching task_done, including the sentinel. join waits for that count to
    # balance. This teaching example assumes a finite sequence of integers and a producer that
    # completes normally. For fallible jobs, catch per-item failures and send an error record
    # while continuing to drain the queue. Otherwise a failed consumer can leave the producer or
    # join waiting indefinitely.
    #
    # 17 · Exceptions, timeouts and cancellation
    #
    # A failed future keeps its exception until retrieved. Keep the input alongside the future to
    # report which item failed. A timeout limits how long the caller waits. It does not stop a
    # running operation. A pending future can usually be cancelled before work begins.

    from concurrent.futures import TimeoutError as FutureTimeout
    from threading import Event

    with ThreadPoolExecutor(max_workers=2) as pool:
        jobs = {pool.submit(int, text): text for text in ['12', 'absent', '17']}
        for future, text in jobs.items():
            try:
                print(text, 'became', future.result())
            except ValueError:
                print('Check the input', text)

    release = Event()
    with ThreadPoolExecutor(max_workers=1) as pool:
        active = pool.submit(release.wait, 10)
        pending = pool.submit(sum, [2, 3])
        try:
            active.result(timeout=0.02)
        except FutureTimeout:
            print('Still waiting. Pending job cancelled?', pending.cancel())
        finally:
            release.set()
        assert active.result() and pending.cancelled()

    # The first task occupies the only worker until the event is set. The second task stays
    # queued. finally opens the gate even if the caller encounters an exception.
    #
    # 18 · Deadlocks and dependencies
    #
    # A deadlock occurs when tasks wait for one another and none can proceed. Suppose a single
    # worker running A submits B to its own pool and waits for B. The only worker is occupied by
    # A. B never starts. The deadlock is described here without running it.

    # Single-worker pool   /   A dependency that cannot run. Move dependency management to the
    # caller. Let workers finish and return values.

    def double(n):
        return 2 * n

    with ThreadPoolExecutor(max_workers=1) as pool:
        first = pool.submit(double, 3).result()
        second = pool.submit(double, first).result()
    print('Dependent result', second)

    # The caller waits outside the pool, allowing the worker to finish both jobs. The two
    # dependent operations offer no parallel speedup. For multiple locks, acquire them in one
    # consistent global order. Avoid holding a lock while waiting for tasks that need that same
    # lock.
    #
    # 19 · Task size and load balancing
    #
    # Six jobs take 6, 5, 4, 3, 2 and 1 time units. Splitting by count can leave one worker with
    # 15 units and one with 6. A better arrangement takes 11 units. No assignment can beat 11
    # whole units on two workers because the total is 21.

    # Same six tasks   /   Different finishing times. The slowest worker determines completion
    # time.

    # For estimated durations, try assigning the longest remaining job to the least loaded
    # worker. A min-heap selects that worker. This heuristic often works well, but it does not
    # guarantee the best schedule for every input.

    import heapq

    def distribute(costs, p):
        if p < 1:
            raise ValueError('Need a worker')
        loads = [(0, i) for i in range(p)]
        assignments = [[] for _ in range(p)]
        for cost in sorted(costs, reverse=True):
            used, i = heapq.heappop(loads)
            assignments[i].append(cost)
            heapq.heappush(loads, (used + cost, i))
        return assignments

    schedule = distribute([6, 5, 4, 3, 2, 1], 2)
    print(schedule, 'Loads', list(map(sum, schedule)))

    # For n jobs the schedule costs O(n log n + n log p + p) time including sorting and
    # initialization. In ProcessPoolExecutor.map, chunksize groups consecutive inputs for
    # transfer. Small chunks give the scheduler more flexibility. Large chunks reduce messaging
    # overhead. This parameter has no effect on ThreadPoolExecutor.map.
    #
    # 20 · Parallel reduction and an important average bug
    #
    # A reduction combines many values into one. Integer addition is associative, so partial sums
    # can be grouped in different ways. Averages need special care. One score of 100 and three
    # scores of 40 have an overall mean of 55. Averaging the two group means would give 70.

    # Reduce pairs   /   Carry the count with the sum. Only divide after combining the totals and
    # counts.

    blocks = [[100], [40, 40, 40]]
    with process_pool() as pool:
        summaries = list(pool.map(workers.block_summary, blocks))
    total = sum(s for s, n in summaries)
    size = sum(n for s, n in summaries)
    print(summaries, 'Overall mean', total / size)
    assert total / size == 55

    # A balanced binary reduction on n inputs needs O(n) total work and O(log n) ideal dependency
    # depth with enough workers. This small example combines results sequentially in the parent.
    # Floating-point addition can vary slightly when reordered. Use math.isclose for appropriate
    # comparisons and math.fsum for accurate summation.
    #
    # 21 · MapReduce with a hash table
    #
    # A student survey contains repeated topic names. Partition responses into batches. Map each
    # batch to a local frequency dictionary. Reduce by adding counts for the same word. A Counter
    # is a dictionary specialized for counting.

    from collections import Counter

    batches = [['graphs', 'heaps', 'graphs'], ['queues', 'heaps'], ['graphs', 'queues']]
    with process_pool() as pool:
        histograms = list(pool.map(workers.histogram, batches, chunksize=1))
    combined = Counter()
    for histogram in histograms:
        combined.update(histogram)
    print('Local tables', histograms)
    print('Combined', combined)
    assert combined == Counter(word for batch in batches for word in batch)

    # Each word is processed once during local counting. Expected merge work is proportional to
    # the total number of entries in local tables. If all words are unique, sending those
    # dictionaries back can be expensive.
    #
    # 22 · Parallel sorting and merging
    #
    # Split the input, sort each block independently and merge the sorted streams with a heap.
    # The built-in sorted function is importable by subprocesses. heapq.merge assumes each input
    # is already sorted.

    # Partition, sort locally and merge. The smallest remaining value must be at the front of one
    # of the sorted streams.

    def block_sort(values, pool, parts=3):
        pieces = [values[a:b] for a, b in partition(0, len(values), parts)]
        ordered_blocks = list(pool.map(sorted, pieces))
        return list(heapq.merge(*ordered_blocks))

    data = [8, 1, 4, 6, 2, 7, 3, 9, 2]
    with process_pool() as pool:
        result = block_sort(data, pool)
    print(result)
    assert result == sorted(data)

    # With k balanced blocks and n items, local sorting takes O(n log(n/k)) comparison work for
    # blocks of size at least two. The parent’s k-way merge costs O(n log k) for k ≥ 2. Total
    # comparison work remains O(n log n). For small lists Python’s built-in sort usually wins
    # because it avoids copying and merging across processes.
    #
    # 23 · Which parts of a graph traversal can overlap?
    #
    # In BFS, all vertices at the same distance form a frontier. Workers can propose neighbours
    # of those vertices independently. The parent removes duplicates and previously seen vertices
    # before starting the next level. A shared neighbour is the important test case.

    # Level-synchronous BFS   /   D is proposed twice. Wait for the whole frontier before
    # assigning the next distance.

    def frontier_bfs(graph, root):
        distance = {root: 0}
        frontier = [root]
        level = 0
        with ThreadPoolExecutor(max_workers=2) as pool:
            while frontier:
                proposals = pool.map(graph.__getitem__, frontier)
                fresh = {v for row in proposals for v in row if v not in distance}
                level += 1
                distance.update({v: level for v in fresh})
                frontier = list(fresh)
        return distance

    graph = {'A': ['B','C'], 'B': ['D','E'], 'C': ['D','F'],
             'D': ['A'], 'E': [], 'F': [], 'G': []}
    dist = frontier_bfs(graph, 'A')
    print(sorted(dist.items()))
    assert dist == {'A':0, 'B':1, 'C':1, 'D':2, 'E':2, 'F':2}

    # graph.__getitem__ performs a lookup equivalent to graph[u]. Only the parent updates
    # distances. This is a teaching model for synchronized layers. Dictionary lookups are too
    # small to justify thread scheduling in typical Python code. A sequential deque is usually
    # the better implementation here.
    #
    # 24 · Mini project — analyse 50 student assessments
    #
    # Each student receives four marks out of 25. Generate reproducible synthetic data, split the
    # rows, compute local statistics and combine them. The pass threshold in this exercise is 60
    # out of 100. Return a count, mean, maximum and number passing. The last batch can have a
    # different size.

    # Class report   /   Four independent batches. The coordinator receives four compact
    # summaries. No student names are required.

    from random import Random

    def class_report(rows, pool, parts=4):
        for row in rows:
            if len(row) != 4 or any(type(mark) is not int or not 0 <= mark <= 25 for mark in row):
                raise ValueError('Expected four integer marks from 0 through 25')
        blocks = [rows[a:b] for a, b in partition(0, len(rows), parts)]
        stats = list(pool.map(workers.assess, blocks))
        n = sum(row[0] for row in stats)
        total = sum(row[1] for row in stats)
        highest = max((row[2] for row in stats), default=None)
        passed = sum(row[3] for row in stats)
        return dict(count=n, mean=total / n if n else None, best=highest, passed=passed)

    rng = Random(42)
    students = [[rng.randint(0, 25) for subject in range(4)] for student in range(50)]
    with process_pool() as pool:
        report = class_report(students, pool)
    print(report)

    # The parent validates data before sending it to workers. For this tiny class, one sequential
    # loop is simpler and likely faster. The project demonstrates partitioning and correctness.
    # For large real datasets, avoid unnecessary full copies and compare against a sequential
    # baseline.
    #
    # 25 · Practice challenges and solutions
    #
    # 1. Partitioning. Divide 17 records among five tasks. Find their sizes and verify that each
    # index appears exactly once.
    # 2. Speedup. If 25% of a job is serial, can eight workers achieve 4× speedup?
    # 3. Early submission. A student writes pool.submit(fetch, job).result() inside a loop.
    # Rewrite it so work overlaps.
    # 4. Data quality. Confirm that a score exactly equal to 60 passes and an empty class has no
    # mean.

    pieces = partition(0, 17, 5)
    print('Block sizes', [b - a for a, b in pieces])
    assert [i for a, b in pieces for i in range(a, b)] == list(range(17))
    print('Ideal speedup', round(ideal_speedup(0.25, 8), 3))

    with ThreadPoolExecutor(max_workers=2) as pool:
        pending_jobs = [pool.submit(fetch, job) for job in requests]
        assert [job.result() for job in pending_jobs] == expected

    with process_pool() as pool:
        assert class_report([[15]*4, [14]*4], pool)['passed'] == 1
        assert class_report([], pool)['mean'] is None
    print('Practice checks passed')

    # The sizes are 4, 4, 3, 3 and 3. The ideal speedup is about 2.91×. Four is the limiting
    # value as worker count grows. Submitting the whole batch before retrieving results allows
    # multiple outstanding jobs. With an unbounded input stream, use a bounded queue or a fixed
    # window of futures.
    #
    # 26 · Test the parallel results against independent answers
    #
    # Check for missing or duplicated indices, empty blocks, negative starting offsets, repeated
    # sort keys and uneven class sizes. Compare actual values and ordering. Avoid tests that
    # require parallel execution to be faster, since the scheduler and available hardware vary.

    partition_cases = 0
    for start in (-5, 0, 7):
        for width in range(51):
            for p in range(1, 13):
                ranges = partition(start, start + width, p)
                flattened = [i for a, b in ranges for i in range(a, b)]
                assert flattened == list(range(start, start + width))
                sizes = [b - a for a, b in ranges]
                assert len(sizes) == min(width, p)
                assert not sizes or max(sizes) - min(sizes) <= 1
                partition_cases += 1

    def reference(rows):
        scores = list(map(sum, rows))
        return dict(count=len(scores), mean=sum(scores)/len(scores) if scores else None,
                    best=max(scores, default=None), passed=len([s for s in scores if s >= 60]))

    checks = 0
    with process_pool() as pool:
        for p in [1, 2, 3, 7]:
            for n in [0, 1, 2, 9, 17, 50]:
                rows = students[:n]
                assert class_report(rows, pool, p) == reference(rows)
                numbers = [sum(row) % 7 - 3 for row in rows]
                assert block_sort(numbers, pool, p) == sorted(numbers)
                checks += 2
        try:
            class_report([[2, 3, 4, 26]], pool)
        except ValueError:
            print('Invalid mark rejected')
        else:
            raise AssertionError('Invalid mark accepted')
    print('Partition cases passed', partition_cases)
    print('Process comparison cases passed', checks)

    print('\n27 · Cleanup and revision')

    # 27 · Cleanup and revision
    #
    # All pools above use context managers and are closed before cleanup. This section removes the
    # temporary worker module. The next run will recreate it.

    if folder.name in sys.path:
        sys.path.remove(folder.name)
    sys.modules.pop(workers.__name__, None)
    folder.cleanup()
    print('Temporary worker files removed')

    # Choosing an approach
    #
    # | Situation | Starting point | Watch for |
    # |---|---|---|
    # | A handful of small calculations | Sequential Python | Parallel overhead |
    # | Blocking I/O calls | Thread pool | Shared mutable state and service limits |
    # | Many awaitable operations | Asyncio | Blocking calls on the event loop |
    # | Independent heavy Python loops | Process pool | Serialization, memory and startup |
    # | Large numerical arrays | Vectorized numerical libraries | Existing native thread pools |
    # | Large batches of similar arithmetic | GPU array frameworks | Transfer cost and available device memory |
    # | Work exceeding one machine | Distributed task systems | Network cost, retries and partial failures |
    #
    # Debugging checklist
    #
    # - A child cannot import a function. Rerun the worker setup and confirm the kernel allows
    # processes.
    # - A worker pool seems stuck. Look for a worker waiting on its own pool, an unmatched queue
    # item or a barrier with too few participants.
    # - Results vary between runs. Check for shared updates, completion-order assumptions and
    # floating-point aggregation.
    # - Adding workers slows the run. Measure task size, transfer costs and CPU capacity. Avoid
    # nesting a large process pool around a library that already uses many threads.
    #
    # GitHub challenge. Benchmark the prime counter with one, two and four workers. Report the
    # machine, input range, median elapsed time and whether startup is included. Include the
    # sequential answer and explain the slowest result as carefully as the fastest one.
    #
    # [100 Days of Python & DSA course
    # repository](https://github.com/hemsush/KCG_CSE_100DaysPythonDSA)

if __name__ == "__main__":
    multiprocessing.freeze_support()
    main()
