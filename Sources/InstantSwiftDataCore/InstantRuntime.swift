// History:
// - 2026-11-06: a delivery pass keeps the claims past their acknowledgement deadline while the session's applier took a
//   frame within one interval (6 s), and gives a write up after the deferral limit (120 s); one late answer replaced a
//   live session about once a minute on a busy Mac, failing every one-shot read in flight (#1942).
// - 2026-11-06: a held write is verified against the server's own rows (an answer taken where it arrives, before it
//   joins this device's view) and completed or discarded only on that evidence; a retained mutation whose effect is
//   unknown is held first when launch left it in the outbox (#696, #134).
// - 2026-11-05: a prune batch names each phase it holds its gates for in their reports and times it; a batch that held
//   them 1 s or more logs its phases' times at notice. A Mac's batches held the server-apply gate 4.5-13.1 s at 1,000
//   facts, unnamed (#1129).
// - 2026-11-05: the prune's batches go on while the last one unloaded closed results and left more (#1500, #303).
// - 2026-11-04: a launch keeps the newest `preloadedLiveQueryResultCount` (10) stored results loaded, as upstream
//   preloads ten; the rest reload from disk when their query subscribes (#1107, #1149).
// - 2026-11-04: a one-shot read waits for its answer while the connection receives or applies frames, up to upstream's
//   30 s, and fails after 5 s without either; a fixed 5 s failed every read behind a tablet's backlog (#1796).
// - 2026-11-04: the acknowledgement-deadline wake keeps one sleeping task that re-checks the deadline when it wakes; each
//   send started one and each acknowledgement cancelled it (#1142).
// - 2026-11-04: a write saved while delivery could send it at once is claimed by its own save and queued on the pump in
//   save order, instead of a claim turn that read it back and fingerprinted it again: 3.06 ms a claim on the phone (#653).
// - 2026-11-04: a window a write's save claimed goes out only on the session generation it was claimed for; after a
//   reconnect it went out ahead of the older writes the disconnect put back (#653).
// - 2026-11-02: a local write's outbox time is assigned under the operation gate, after the tail, on every path: the
//   typed transact, `transact(operations:)` and Send Again passed a time read before the gate, so writes made in one
//   millisecond tied and went out in id order; the typed path's facts carry the assigned time (#1648).
// - 2026-11-04: eviction reads only the file records of the ids it is given (#1104).
// - 2026-11-04: a prune that unloads a closed result marks it where it is and releases its entities from memory only,
//   under the batch's gates, by the residency sweep's rule; its reopening reads its rows where they are (#1500).
// - 2026-11-04: a live query's acknowledgement entries go when its last registration ends, and revisions come from one
//   counter, so a key forgotten and answered again still moves past any revision read before (#541).
// - 2026-11-04: a residency sweep releases from memory, every 64 local writes or result-carrying frames, the entities no
//   stored result owns, no outbox row touches and no observer shows; they stay on disk, as a relaunch leaves them
//   (#1145). On a phone recording the store grew about 13,000 facts an hour until the next relaunch.
// - 2026-11-04: a write, local or the server's, reads every fact this device keeps of each entity it names that memory
//   lacks, with the deferred values it already read, and prepares against the whole entity: one written in part was
//   saved as a new one, deleting its other facts from SQLite, and a strict update of it threw (#1165).
// - 2026-11-05: a live refresh names the attribute revision its translation limited the restated results' nested includes
//   at, and their saves at that revision take them as they are instead of limiting them again (#1109).
// - 2026-10-31: a server frame plans in two persistence turns after its seed, the reduction's context in the planning
//   reads' turn and the first reverse body page in the plan's; no pass reads the empty page after its last row, and the
//   plan's end and the status read share a turn (#1494).
// - 2026-10-31: a retried server apply's gate-held event names where each earlier attempt went stale (#1494).
// - 2026-10-31: a server frame plans in fewer persistence turns: its restated results' retractions, saves and protection
//   in one read transaction, and no body page read when its plan holds no body (#1494).
// - 2026-10-31: a query observation is one stream: the store yields into it, a live query's server error writes into it
//   under the same lock, and its consumer reads it in its own pull, deferred values included; a live observation ran
//   five forwarding tasks, each resumed by every emission, and a local one two (#1493).
// - 2026-10-31: a one-shot read leaves its answer in the query cache by its digest: an answer the row holds updates the
//   row's time, revisions and sequence and encodes nothing; a first or changed one is encoded on the reader's task, not
//   the persistence actor (#1498).
// - 2026-10-31: no live-query result's write waits: every refresh stores its result as its rows (#1426), so an
//   unsubscribe and the close write nothing more, the interval and its timer are gone, and
//   `flushPendingLiveQueryResults()` writes nothing.
// - 2026-10-30: a changed live-query result's JSON waits for the app's flush, an unsubscribe or the close instead of
//   being written whole every five minutes; the interval is nil unless a test sets one (#1426).
// - 2026-10-29: the acknowledgement deferral times a frame from its last server-apply progress, so a slow rebase keeps
//   its claims and its session past 120 s and only a frame that stopped is treated as stuck (#1383). A server fact on a
//   slot no pending write sets, and the store leaves empty, is kept without the whole-component rebase: a list
//   restating an unset field as null on each new row declined every frame of a live recording (#1378).
// - 2026-10-27: a server apply's reduction finds a slot's pending writers, and reads their values, under every name a
//   write gives the slot: a device's preview link was written under its forward identity and held under its id, so
//   every frame restating the recording declined into the whole-component rebase (#1270). The gate-held line names
//   the attribute that declined a frame, which only the debug-level decline named (#1270).
// - 2026-10-25: compaction asks the app's hold once, before the operation gate, and under it re-checks only what reads
//   at once, so the gate's hold is the VACUUM's own (#1136).
// - 2026-10-25: a one-shot read answers as the local read does, a local observation's first answer without the
//   operation gate, and writes its query-cache row after it, revision-checked (#1134).
// - 2026-10-25: a delivery pass takes the retry window's gate turn only when a failed write waits to be retried, and a
//   write's acknowledgement asks for a pass only when a write waits to be claimed or retried: delivery took two claims
//   and two retry turns per write (#1130).
// - 2026-10-25: the gate holders that write no store facts say so as they take the gate (the server apply's snapshot,
//   plan and catch-up, the acknowledgement, a registration, the local reads, the retry window, an upload's record, the
//   VACUUM, the delivery claim, the status reads), and a prune batch names the entities it releases, so a hydration's
//   re-check no longer waits for them; adopting another connection's writes reads as writing anything (#1133).
// - 2026-10-25: connectionStatus(), observeConnectionStatus() and observeAuthSession() no longer take the operation
//   gate: they answer from the latest status inputs and session the writers computed under it, and the registries hand
//   a new observer their latest value in the same turn as any publish (#1132).
// - 2026-10-25: a prune batch holds the server-apply gate as well as the operation gate, at background priority, so no
//   batch commits inside a frame's apply, which made the frame plan again behind the next batch (#1129).
// - 2026-10-25: a closed result larger than a prune batch is released over later batches, each deleting and checking
//   the next whole entities of its released row's ownership rows; its batch deleted them all by cascade (#1129).
// - 2026-10-25: a server apply's retry reuses its restated results' retractions and saves from its first attempt while
//   the query-result and attribute revisions hold, and the first attempt works out the saves before the retractions'
//   protection, so the retry, which plans holding the operation gate, no longer decodes and encodes them again (#1128).
// - 2026-10-25: a prune batch checks at most a batch of the facts its results released and leaves the rest to the next
//   batches, each its own hold of the operation gate, and decodes the results it may drop on the read connection first:
//   the closed $files list's 75,640 facts were one 1.7 s hold in #1074's exercise (#1129).
// - 2026-10-24: the cadence prune runs in a task of its own after the refresh that asked for it, instead of inside the
//   frame applier, which held the server-apply gate for the whole prune (#1129).
// - 2026-10-24: a closed result loads back in operation-gate holds of at most 2,048 facts under a per-key registration
//   lease the prune honours, and the registration's own hold loads none of it; the $files list's reload held the gate
//   about 1.3 s in one commit after its read moved out, and its registration now holds it 24 ms (#1131).
// - 2026-10-24: registering an observer holds the operation gate only to record the registration and commit a closed
//   result's reload: its add-query goes out after the gate, and the closed result is read and decoded on the read
//   connection before it; one registration held the gate 5.0-7.8 s on builds 121-126, and 1,617 ms for the $files
//   list's 75,640 facts in #1074's exercise (#1131). A one-shot read sends its add-query after the gate too (#1135).
// - 2026-10-24: a discard of a failed write whose receipt records no materialized effect removes its row alone and keeps
//   the cached store; it read the whole outbox, copied and diffed every resident fact and dropped the cache (#1103).
// - 2026-10-24: an upload, a read by id, a delete and an eviction read and publish the device's file records only while
//   an observation of them is open, and a failed publish no longer fails the call; each read every record (4,264 on
//   one phone, about 3 MB of JSON), the upload under the operation gate about eleven times a minute while recording,
//   and one record that did not decode failed them all after their work was done (#1072).
// - 2026-10-24: deleteStoredFile(id:) finds its file in the device's own record, else by a `$files` query on its id; it
//   listed every file the account holds, and on build 123 that list timed out while a chunk was being removed (#654).
// - 2026-10-24: the add-query-ok of a one-shot query that ended before it landed is not applied, as upstream drops an
//   answer for a query `querySubs` no longer holds; the whole $files list's late answer was applied, then pruned, every
//   minute (#654).
// - 2026-10-24: a file read or downloaded by id without a name, which this device holds no record of, is looked up by a
//   `$files` query on its id; it was a query of every file the account holds (9,455 files, about 27 MB on one phone),
//   whose answer the server apply and then the prune loaded and dropped again once a minute while recording (#654, #932).
// - 2026-10-23: a live-query prune batch reads the hot store's facts of only the entities its results held and retracts
//   the ones it drops in place, at bootstrap too; it copied the store, then replaced and indexed it again (#654).
// - 2026-10-23: a refused write's rollback is prepared from the hot store's indexes as the operation gate leaves them,
//   not from a snapshot of every fact indexed again (#1035).
// - 2026-10-23: an upload through storage keeps no copy of its file, a record without a copy downloads by its
//   stored name, and evictStoredFiles(ids:) removes copies whose $files record has their size (#959).
// - 2026-10-23: the server apply's gate-held event names its path (reduced, or why it peeled and replayed its whole
//   component), its attempt, the writes it peeled and replayed, and where its commit spent its time inside the
//   persistence actor (#932).
// - 2026-10-23: a server apply's resident-outbox patch reads only the rows the in-memory outbox holds, in one outbox
//   turn per page; it read and decoded every staged row, 0.8-1.3 s of the gate at 2,560 pending (#932).
// - 2026-10-23: the #296 reduction places a server fact on an entity a surviving pending write deletes last (a live
//   line its final deletes, while the server still shows the row): the store keeps it deleted, and the fact patches
//   the receipt that holds the slot's base, instead of peeling and replaying every pending write (#932).
// - 2026-10-23: a server apply works out its restated live-query results' saves (ownership rows that leave and join,
//   and the JSON when it is written) before it takes the operation gate, under the revision the commit checks; the
//   commit diffed them under the gate (#932).
// - 2026-10-23: after one stale attempt, a server apply's next attempt holds the operation gate from its seed to its
//   plan only, instead of five stale attempts and then an apply that held the gate from seed to commit; the gate-held
//   event reports how long it held the gate to plan (#932).
// - 2026-10-23: the local reader's one-shot read takes no operation gate and writes nothing, reads what this device keeps
//   on disk by a lookup attribute, and hydrations read deferred values on the read connection, waiting for a holder
//   only when it may be writing what they read; the server apply names its writes (#1006).
// - 2026-10-23: compactLocalCache(holdingWhile:) gives the cache's free pages back with one VACUUM when a quarter of
//   the file and 64 MB are free, under the operation gate, never while the device is hot, in Low Power Mode, short of
//   disk, cancelled, or held by the app; on one iPhone 676 MB of a 916 MB cache were free pages (#1015).
// - 2026-10-23: the steady-state sync tasks (automatic connection, the session's reader and frame applier,
//   reconnects, the delivery pump, stream catch-up) run at liveSyncTaskPriority when the app sets it; nil, the default,
//   keeps the priority of the task that opened or connected the runtime (#590).
// - 2026-10-23: a server apply's gate hold of 250-999 ms is logged at notice, not info, so a host that counts info lines
//   per minute still receives each such hold with its fields (#932).
// - 2026-10-23: a live operation's own failure (a one-shot query cancelled or answered with an error, a query's
//   encoding, registration or removal, a stream reader's, a share observation's) no longer stores the connection as
//   `.errored`; one failed query left open sockets reading errored for hours on builds 114-116 (#1024).
// - 2026-10-28: a prune batch reads the hot store's residency of what it releases, not every fact of those entities,
//   checks a kept entity again only where it releases more of it, and runs inside a maintenance activity that stops it
//   between batches before a suspension (#1319).

import Foundation
import IssueReporting
import os

package struct InstantLiveInfiniteQueryChunkObservation: Sendable {
  package var stream: AsyncStream<InstantQueryEmission>
  package var cancel: @Sendable () async -> Void
}

package struct InstantQueryObservationLease: Sendable {
  package var stream: AsyncStream<InstantQueryEmission>
  package var cancel: @Sendable () async -> Void

  package init(
    stream: AsyncStream<InstantQueryEmission>,
    cancel: @escaping @Sendable () async -> Void
  ) {
    self.stream = stream
    self.cancel = cancel
  }

  package static func finished() -> Self {
    let finished = AsyncStream<InstantQueryEmission>.makeStream(
      bufferingPolicy: .bufferingNewest(1)
    )
    finished.continuation.finish()
    return Self(stream: finished.stream, cancel: {})
  }
}

/// One late-installable, exact asynchronous termination boundary.
///
/// Setup code creates this owner before its first suspension. Cancellation can
/// therefore win before a resource exists; installing that resource later
/// starts its cleanup immediately. Natural completion also starts cleanup, but
/// does not masquerade as caller cancellation at the `completeSetup` handoff.
/// Cleanup never runs while the state lock is held.
// SAFETY: `lock` protects every mutable setup, operation, cancellation, and
// waiter field.
package final class InstantAsyncCancellationOwner: @unchecked Sendable {
  // SAFETY: each box is captured and mutated by exactly one cleanup Task; that
  // task serializes access across executor hops.
  private final class OperationBox: @unchecked Sendable {
    private var operation: (@Sendable () async -> Void)?

    init(_ operation: @escaping @Sendable () async -> Void) {
      self.operation = operation
    }

    func run() async {
      var operation = self.operation
      self.operation = nil
      await operation?()
      operation = nil
    }
  }

  private let lock = NSLock()
  private var operation: (@Sendable () async -> Void)?
  private var didInstallOperation = false
  private var isCleanupRequested = false
  private var isExplicitCancellationRequested = false
  private var activeOperationCount = 0
  private var didStartCleanup = false
  private var didFinishCleanup = false
  private var didCompleteSetup = false
  private var continuations: [CheckedContinuation<Void, Never>] = []

  package init() {}

  package init(cancelAndWait operation: @escaping @Sendable () async -> Void) {
    self.operation = operation
    self.didInstallOperation = true
  }

  package func install(cancelAndWait operation: @escaping @Sendable () async -> Void) {
    let operationToStart = lock.withLock { () -> (@Sendable () async -> Void)? in
      precondition(!didInstallOperation, "Cancellation cleanup can only be installed once.")
      didInstallOperation = true
      self.operation = operation
      return takeCleanupOperationIfReady()
    }
    if let operationToStart { start(operationToStart) }
  }

  package func completeSetup() -> Bool {
    lock.withLock {
      precondition(!didCompleteSetup, "Cancellation setup can only complete once.")
      didCompleteSetup = true
      return isExplicitCancellationRequested
    }
  }

  package func cancel() {
    requestCancellation(unlessSetupCompleted: false)
  }

  /// Cancels setup only while this owner still owns the resource handoff.
  /// `completeSetup` and this operation linearize under the same lock: once
  /// setup completes, ordinary resource cancellation belongs to the returned
  /// lease rather than the setup task's cancellation handler.
  package func cancelBeforeSetupCompletes() {
    requestCancellation(unlessSetupCompleted: true)
  }

  private func requestCancellation(unlessSetupCompleted: Bool) {
    let operation = lock.withLock { () -> (@Sendable () async -> Void)? in
      if unlessSetupCompleted, didCompleteSetup { return nil }
      isExplicitCancellationRequested = true
      isCleanupRequested = true
      return takeCleanupOperationIfReady()
    }
    if let operation { start(operation) }
  }

  /// Finishes exact cleanup without converting a successfully built finite
  /// observation into a caller-cancelled setup result.
  package func finish() {
    let operation = lock.withLock { () -> (@Sendable () async -> Void)? in
      isCleanupRequested = true
      return takeCleanupOperationIfReady()
    }
    if let operation { start(operation) }
  }

  package func unlessCancelled(_ action: @Sendable () -> Void) {
    let shouldRun = lock.withLock {
      guard !isCleanupRequested else { return false }
      activeOperationCount += 1
      return true
    }
    guard shouldRun else { return }
    action()
    finishOperation()
  }

  package func wait() async {
    await withCheckedContinuation { continuation in
      let shouldResume = lock.withLock {
        if didFinishCleanup { return true }
        continuations.append(continuation)
        return false
      }
      if shouldResume { continuation.resume() }
    }
  }

  private func finishOperation() {
    let operation = lock.withLock { () -> (@Sendable () async -> Void)? in
      activeOperationCount -= 1
      return takeCleanupOperationIfReady()
    }
    if let operation { start(operation) }
  }

  private func takeCleanupOperationIfReady() -> (@Sendable () async -> Void)? {
    guard
      isCleanupRequested,
      didInstallOperation,
      activeOperationCount == 0,
      !didStartCleanup,
      let operation
    else { return nil }
    didStartCleanup = true
    self.operation = nil
    return operation
  }

  private func start(_ operation: @escaping @Sendable () async -> Void) {
    let operationBox = OperationBox(operation)
    Task { [self, operationBox] in
      await operationBox.run()
      finishCleanup()
    }
  }

  private func finishCleanup() {
    let continuations: [CheckedContinuation<Void, Never>] = lock.withLock {
      guard !didFinishCleanup else { return [] }
      didFinishCleanup = true
      let continuations = self.continuations
      self.continuations.removeAll()
      return continuations
    }
    for continuation in continuations {
      continuation.resume()
    }
  }
}

/// Owns one restartable asynchronous service through its exact completion.
///
/// A stop request latches the owner before it cancels the current task and
/// returns a stable handle to that exact task. Natural completion clears only
/// the matching token, so an older task can never erase a replacement. The
/// owner retains no completed task or operation closure.
// SAFETY: `lock` protects the token, suspension, and task fields. A Task handle
// is safe to copy across concurrency domains and its value is awaited without
// holding the lock.
package enum InstantStandardQuerySetupCheckpoint: Equatable, Sendable {
  case localObservationInstalled
}

package enum InstantLiveInfiniteQuerySetupCheckpoint: Equatable, Sendable {
  case beforePersistedPageInfoLoad
  case localObservationInstalled
}

private struct InstantLiveInfiniteQueryChunkObservationLease<Element: Sendable>: Sendable {
  var stream: AsyncStream<Element>
  var cancel: @Sendable () async -> Void
}

/// What an observation consumer's pull does with one element it read (#1493).
private enum InstantObservationPullStep<Element: Sendable>: Sendable {
  case deliver(Element)
  /// A newer element is queued behind this one: read that instead.
  case skip
  /// The observation cannot go on: end it.
  case end
}

/// The stream an observation's consumer iterates (#394, #1493).
///
/// The consumer reads the inner stream in its own pull, so an emission the store writes resumes the consumer and no
/// task besides; deferred values, when the plan selects them, are read in the same pull (`step`), on the cooperative
/// pool, never on the consumer's actor. The inner stream's continuation is held by its writer, so its `onTermination`
/// never runs when the consumer simply stops iterating: this stream's storage holds a release token instead. When the
/// consumer drops the stream and its iterator, as returning out of `for await` does, or its task is cancelled while it
/// waits, the token ends the observation. A consumer that keeps the stream keeps the observation.
private enum InstantObservationConsumerStream {
  static func make<Element: Sendable>(
    _ inner: AsyncStream<Element>,
    step: (@concurrent @Sendable (Element) async -> InstantObservationPullStep<Element>)? = nil,
    onRelease: @escaping @Sendable () -> Void
  ) -> AsyncStream<Element> {
    let reader = Reader(inner.makeAsyncIterator(), step: step, release: Release(onRelease))
    return AsyncStream(unfolding: { await reader.next() }, onCancel: { reader.release.fire() })
  }

  // SAFETY: `lock` guards `action`, which runs at most once.
  final class Release: @unchecked Sendable {
    private let lock = NSLock()
    private var action: (@Sendable () -> Void)?

    init(_ action: @escaping @Sendable () -> Void) {
      self.action = action
    }

    func fire() {
      let action = lock.withLock { () -> (@Sendable () -> Void)? in
        defer { self.action = nil }
        return self.action
      }
      action?()
    }

    deinit {
      fire()
    }
  }

  // SAFETY: one consuming task calls `next()` at a time: the inner stream's lock admits one awaiting consumer and traps
  // a second, so `iterator` is never accessed concurrently.
  final class Reader<Element: Sendable>: @unchecked Sendable {
    private var iterator: AsyncStream<Element>.Iterator
    private let step: (@concurrent @Sendable (Element) async -> InstantObservationPullStep<Element>)?
    let release: Release

    init(
      _ iterator: AsyncStream<Element>.Iterator,
      step: (@concurrent @Sendable (Element) async -> InstantObservationPullStep<Element>)?,
      release: Release
    ) {
      self.iterator = iterator
      self.step = step
      self.release = release
    }

    @concurrent
    func next() async -> Element? {
      while let element = await iterator.next() {
        guard let step else { return element }
        switch await step(element) {
        case let .deliver(delivered):
          return delivered
        case .skip:
          continue
        case .end:
          release.fire()
          return nil
        }
      }
      return nil
    }
  }
}

private final class InstantLiveObservationTermination: Sendable {
  private let owner: InstantAsyncCancellationOwner

  init(_ action: @escaping @Sendable () async -> Void) {
    self.owner = InstantAsyncCancellationOwner(cancelAndWait: action)
  }

  func run() async {
    owner.cancel()
    await owner.wait()
  }
}

/// The server refused a stream this device writes, or its stored content cannot be resent from the server's offset;
/// asking again cannot succeed, so the stream stays on this device (#329).
private struct InstantStreamWriterRefusal: Error {
  var message: String
}

package struct InstantLocalPersistenceMigration: Sendable {
  package var name: String
  package var affectedAttributeIDs: Set<String>
  package var transformAttribute:
    @Sendable (InstantAttribute) throws -> InstantAttribute
  package var transformTriple:
    @Sendable (InstantTriple) throws -> InstantTriple
  package var transformMutation:
    @Sendable (PendingMutation) throws -> PendingMutation

  package init(
    name: String,
    affectedAttributeIDs: Set<String>,
    transformAttribute: @escaping @Sendable (InstantAttribute) throws
      -> InstantAttribute,
    transformTriple: @escaping @Sendable (InstantTriple) throws -> InstantTriple,
    transformMutation: @escaping @Sendable (PendingMutation) throws
      -> PendingMutation
  ) {
    self.name = name
    self.affectedAttributeIDs = affectedAttributeIDs
    self.transformAttribute = transformAttribute
    self.transformTriple = transformTriple
    self.transformMutation = transformMutation
  }
}

public struct InstantRuntimeConfiguration: Sendable {
  public static let defaultAPIURI = URL(string: "https://api.instantdb.com")!
  public static let defaultWebSocketURI = URL(
    string: "wss://api.instantdb.com/runtime/session"
  )!

  public var appID: String
  public var apiURI: URL
  public var websocketURI: URL
  public var firstPartyURL: URL?
  public var persistenceURL: URL
  public var initialAttributes: [InstantAttribute]
  public var deferredValueResidency: InstantDeferredValueResidencyPolicy
  /// Attributes a local read can look up on disk (#1006). See ``InstantLocalLookupPolicy``.
  public var localLookup: InstantLocalLookupPolicy = .none
  public var now: @Sendable () -> InstantTimestamp
  public var makeID: @Sendable () -> String
  public var refreshTokenVerifier: InstantRefreshTokenVerifier
  public var guestAuthenticator: InstantGuestAuthenticator
  public var magicCodeExchange: InstantMagicCodeExchange
  public var idTokenExchange: InstantIDTokenExchange
  public var oauthExchange: InstantOAuthExchange
  public var authTokenInvalidator: InstantAuthTokenInvalidator
  public var mutationTransport: InstantMutationTransportClient
  public var liveTransport: InstantLiveTransportClient?
  public var autoConnectLiveTransport: Bool
  /// The priority of the runtime's steady-state sync tasks: the automatic connection, the live session's reader and
  /// frame applier (server results, acknowledgements), reconnects, the mutation delivery pump and the stream writers'
  /// catch-up. `nil`, the default, starts them at the priority of the task that opened the runtime or connected it, as
  /// before; an app that opens it from a user-initiated task runs them on the performance cores for the process's life
  /// (#590: 64 of 125 CPU-seconds at user-initiated while recording, build 114). Local writes and reads keep their
  /// callers' priority whatever this is.
  ///
  /// `.utility` moves that work toward the efficiency cores, and also behind every busier task: on a Mac whose cores were
  /// saturated by higher-priority work, utility sync tasks made almost no progress. Set it only after measuring, on the
  /// device, that a write still reaches the server and a server change still reaches the screen as fast (#590).
  ///
  ///     var configuration = InstantRuntimeConfiguration(appID: appID, persistenceURL: url)
  ///     configuration.liveSyncTaskPriority = .utility
  public var liveSyncTaskPriority: TaskPriority?
  public var liveShareContract: InstantLiveShareContract?
  public var userCookieSyncClient: InstantUserCookieSyncClient
  public var platformAppClient: InstantPlatformAppClient
  public var appBuilderCodeGenerator: AppBuilderCodeGeneratorClient
  public var startupTrace: InstantStartupTrace = .disabled
  /// What bootstrap does with a retained mutation that has no SQLite-owned preparation receipt (#696): move it aside,
  /// whole, and synchronize every other write (the default), or keep refusing every live connection as 1.9.9 did.
  public var retainedMutationsWithoutPreparationReceipt: InstantRetainedMutationRecovery = .quarantine
  /// What local-cache compaction asks of the device before its `VACUUM` (#1015): its heat, Low Power Mode, and the room
  /// on the cache's volume. Tests replace it.
  package var storageMaintenanceConditions: @Sendable (_ cacheURL: URL) -> InstantStorageMaintenanceConditions =
    InstantStorageMaintenanceConditions.current(cacheURL:)
  /// Runs while compaction holds the operation gate, just before its `VACUUM` (#1015).
  package var onLocalCacheVacuumStartingForTesting: (@Sendable () async -> Void)? = nil
  package var actorHopRecorder: InstantActorHopRecorder?
  /// Every request, acquisition, release and cancellation on the operation gate, so an exercise can measure each
  /// caller's wait and each holder's hold under contention (#1074). It runs on the gate's actor, in the same turn as
  /// the step it reports, so it must only record. Nil, the default, costs one nil check per step.
  var operationGateTimeline: (@Sendable (AsyncSerialGate.TimelineEvent) -> Void)? = nil
  package var isLocalOnly: Bool
  package var localPersistenceMigrations: [InstantLocalPersistenceMigration] = []
  var queryCachePruningPolicy = InstantQueryCachePruningPolicy(
    maxAgeMilliseconds: 1_000 * 60 * 60 * 24 * 7 * 52,
    maxEntries: 1_000,
    maxEncodedJSONBytes: 1_000_000
  )
  var queryCachePruningWriteInterval = 64
  var liveQueryResultPruningPolicy = InstantLiveQueryResultPruningPolicy(
    maxAgeMilliseconds: 1_000 * 60 * 60 * 24 * 7 * 52,
    maxEntries: 1_000,
    maxTripleCount: 1_000_000
  )
  var liveQueryResultPruningWriteInterval = 64
  /// How many committed local writes and server frames that restate results start a residency sweep (#1145): the
  /// entities no stored result owns, no outbox row touches and no observer shows leave memory, as a relaunch leaves them,
  /// and stay on disk. `Int.max` never sweeps.
  var residencySweepWriteInterval = 64
  /// How many stored live-query results a launch keeps loaded, the newest by when the server last stated them (#1107,
  /// #1149). Upstream `PersistedObject` preloads the `preloadEntryCount` (10) most recently updated query results and
  /// loads any other when its query subscribes; the rest are unloaded where they are (#1500) and reload from disk when
  /// their query subscribes again. `Int.max` keeps every stored result loaded.
  var preloadedLiveQueryResultCount = 10
  /// How many result triples one prune batch removes or checks before it releases the operation gate (#303, item 6). The
  /// experiment's large store held the gate 5.8-13.2 s to prune 24 results of about 2,500 triples each while a transact
  /// waited; `nil` prunes everything at once. 1,000 since #1129: a batch also holds the server-apply gate, so a refresh
  /// that arrives during one waits for it, and a batch of 5,000 held both about 100 ms.
  var liveQueryResultPruneBatchTripleCount: Int? = 1_000
  /// A prune batch that holds its gates this long or longer logs one notice with each phase's milliseconds (#1129). On
  /// 2026-11-04 a Mac's batches held the server-apply gate 4.5-13.1 s each at 1,000 facts, and nothing named the phase.
  var liveQueryResultPruneSlowBatchMilliseconds = 1_000
  /// What keeps the process running while the live-query prune works, and says when the system is about to suspend it
  /// (#1319).
  public var maintenanceActivity = InstantMaintenanceActivity.live
  /// How many of a closed result's facts one operation-gate hold loads back when its query reopens (#1131). The reload
  /// of the `$files` list's 75,640 facts held the gate about 1.3 s in one hold on the Mac mini after its read moved out
  /// of the gate; 2,048 facts are about 30 ms there.
  var liveQueryResultReloadChunkTripleCount = 2_048
  /// Runs after each prune batch, with the number of results it removed.
  var onLiveQueryResultPruneBatchFinishedForTesting: (@Sendable (_ removedResultCount: Int) async -> Void)? = nil
  /// Runs as each prune batch starts, holding the operation gate.
  var onLiveQueryResultPruneBatchHoldsOperationGateForTesting: (@Sendable () async -> Void)? = nil
  /// Each prune batch's phases and their times, once it leaves its gates (#1129).
  var onLiveQueryResultPruneBatchTimedForTesting: (@Sendable (InstantPruneBatchTiming) async -> Void)? = nil
  var liveReconnectSleep: @Sendable (UInt64) async throws -> Void =
    instantLiveDefaultTimeoutSleep
  /// How the live socket's route watcher waits out a backoff or the minute between two moves (#1237).
  var liveRouteSleep: @Sendable (UInt64) async throws -> Void = instantLiveDefaultTimeoutSleep
  /// The clock the live socket's route preference and moves read (#1237); tests move it with their sleep.
  var liveRouteNow: @Sendable () -> ContinuousClock.Instant = { .now }
  var liveMutationDeadlineSleep: @Sendable (UInt64) async throws -> Void =
    instantLiveDefaultTimeoutSleep
  /// The process this runtime's delivery claims belong to, and how it tells that another claimant's process has ended
  /// (#990). Tests give each simulated launch its own.
  var outboxClaimantProcess = InstantOutboxClaimantProcess.current
  /// The backoff for writes and add-queries the server answered with a transient error (#376, #360).
  var liveServerErrorRetryPolicy = InstantServerErrorRetryPolicy()
  /// The longest a refused re-send waits, parked, for a result from the server that shows the values it set (#441).
  /// It waits only while the connection still owes the first answer to a registered live query, so the wait ends when
  /// a result shows the values or the server has answered them all; this bounds a connection whose answers stall.
  /// 0 never waits.
  var refusedReSendServerResultWaitMilliseconds: Int64 = 30_000
  /// Sleeps before a live query is sent again on the same socket after a transient server error (#360).
  var liveQueryRetrySleep: @Sendable (UInt64) async throws -> Void = instantLiveDefaultTimeoutSleep
  /// Runs each time a write or a live query is scheduled for another attempt after a transient server error.
  package var onServerErrorRetryScheduledForTesting:
    (@Sendable (_ owner: InstantServerErrorRetryOwner, _ attempt: Int, _ delayMilliseconds: UInt64) async -> Void)? =
      nil
  /// How long the durable acknowledgement deadline keeps waiting behind one server frame that the receive loop is
  /// still applying (#296). This is not a network timeout: the frame proves the server answered, and the deadline
  /// keeps running every six seconds while the frame applies. The bound exists only to treat a stuck frame as stuck.
  /// Measured: one frame's optimistic rebase of a 2,487-mutation outbox took 22-25 s on an iPhone (Recording 023);
  /// 120 s leaves room for that and still reports a real hang within two minutes. 0 disables the deferral.
  package var acknowledgementDeferralLimitMilliseconds: Int64 = 120_000
  /// Whether a server apply first drops the server facts that cannot change the authoritative base under the
  /// pending writes, so a frame that only restates what the device shows prunes and records its results without
  /// peeling and replaying the outbox (#296). False keeps the whole-component rebase for every frame; the
  /// differential tests run both and compare every read.
  package var reducesServerApplyToAffectedOverlays = true
  package var explicitMutationTransportDeadlineSleep:
    @Sendable (UInt64) async throws -> Void = instantLiveDefaultTimeoutSleep
  package var explicitMutationClaimRenewalSleep:
    @Sendable (UInt64) async throws -> Void = instantLiveDefaultTimeoutSleep
  package var explicitMutationCleanupWatchdogSleep:
    @Sendable (UInt64) async throws -> Void = instantLiveDefaultTimeoutSleep
  package var exactCloseWatchdogSleep: @Sendable (UInt64) async throws -> Void =
    instantLiveDefaultTimeoutSleep
  var onLiveQueryResultPruneActiveKeysCapturedForTesting:
    (@Sendable (Set<String>) async -> Void)? = nil
  package var onLiveInfiniteQuerySetupCheckpointForTesting:
    (@Sendable (InstantLiveInfiniteQuerySetupCheckpoint) async -> Void)? = nil
  package var onStandardQuerySetupCheckpointForTesting:
    (@Sendable (InstantStandardQuerySetupCheckpoint) async throws -> Void)? = nil
  package var onStandardQueryObservationCleanupStartedForTesting:
    (@Sendable () async -> Void)? = nil
  package var onFileUploadProgressLoadingPublishedForTesting:
    (@Sendable () async throws -> Void)? = nil
  package var onStoredFilesRemoteSnapshotMergedForTesting:
    (@Sendable (_ fileCount: Int) async -> Void)? = nil
  package var onStoredFilesRemoteSnapshotPublishedForTesting:
    (@Sendable (_ fileCount: Int) -> Void)? = nil
  package var onLocalInfiniteQueryObservationInstalledForTesting:
    (@Sendable () async -> Void)? = nil
  package var onLiveInfiniteQueryPreBootstrapPayloadAcquiredForTesting:
    (@Sendable (_ valueCount: Int) async throws -> Void)? = nil
  package var onLiveInfiniteQueryDeferredHydrationAcquiredForTesting:
    (@Sendable (_ valueCount: Int) async -> Void)? = nil
  /// Runs before a query observation hydrates deferred values for one emission, with that
  /// emission's sequence. Tests land a write here to make the emission stale.
  package var onDeferredQueryEmissionHydrationStartingForTesting:
    (@Sendable (_ sequence: Int64) async -> Void)? = nil
  /// Runs after a hydration read deferred values without the operation gate and before it checks that the emission is
  /// still current (#473), with the query's id. Tests hold the gate or land a write here.
  package var onDeferredValuesReadWithoutOperationGateForTesting:
    (@Sendable (_ queryID: String) async -> Void)? = nil
  package var liveInfiniteQueryRetirementWatchdogSleep:
    @Sendable (UInt64) async throws -> Void = instantLiveDefaultTimeoutSleep
  package var onLiveInfiniteQueryRetirementCleanupStartedForTesting:
    (@Sendable (_ subscriptionID: Int) async -> Void)? = nil
  package var onLocalInfiniteQueryNavigationRequestAcquiredForTesting:
    (@Sendable (_ valueCount: Int) async throws -> Void)? = nil
  package var onLocalInfiniteQueryHydrationRequestAcquiredForTesting:
    (@Sendable (_ sequence: Int64, _ valueCount: Int) async throws -> Void)? = nil
  package var onLocalInfiniteQueryTerminalPublishedBeforeObservationCleanupForTesting:
    (@Sendable () async -> Void)? = nil
  package var onAutomaticMutationPumpRetryWindowCompletedForTesting:
    (@Sendable () async -> Void)? = nil
  /// Runs before the delivery pump sends a window a write's own save claimed (#653), with the window's write ids. Tests
  /// pause here and end the session the window was claimed on.
  package var onClaimedAtSaveDeliveryStartingForTesting:
    (@Sendable (_ mutationIDs: [String]) async -> Void)? = nil
  package var onManualSynchronizationBlockerBeforeConnectionGateForTesting:
    (@Sendable () async -> Void)? = nil
  package var onAutomaticLiveConnectionTaskStartedForTesting:
    (@Sendable () async -> Void)? = nil
  package var onStartupCookieSyncTaskStartedForTesting:
    (@Sendable () async -> Void)? = nil
  package var onLiveReceiverEventAcquiredForTesting:
    (@Sendable () async -> Void)? = nil
  package var onLiveSessionOpenedBeforeReceiverStartForTesting:
    (@Sendable () async -> Void)? = nil
  /// Runs inside `observeAuthSession()` after it holds the operation gate, before its awaits (#303).
  package var onAuthSessionObservationHoldsOperationGateForTesting:
    (@Sendable () async -> Void)? = nil
  package var onLiveQueryUnregisterFailureBeforeConnectionErrorForTesting:
    (@Sendable () async -> Void)? = nil
  package var onLiveQueryOnceAcknowledgedForTesting:
    (@Sendable () async throws -> Void)? = nil
  /// How long a one-shot read waits for the server's answer while its connection receives no frame and applies none
  /// (#1796): the stall F41 asks to make loud.
  package var liveQueryAcknowledgementStallMilliseconds: UInt64 = 5_000
  /// The longest a one-shot read waits for the server's answer while frames keep arriving or applying ahead of it:
  /// upstream `Reactor.js`'s `QUERY_ONCE_TIMEOUT` (#1796).
  package var liveQueryAcknowledgementLimitMilliseconds: UInt64 = 30_000
  /// Runs after a reopened live query read its closed stored result and before it commits the reload (#1131), with the
  /// query's registration key. Tests pause here to see what waits for that read.
  package var onUnloadedLiveQueryResultReadForTesting:
    (@Sendable (_ registrationKey: String) async -> Void)? = nil
  /// Runs after each chunk of a closed result's reload left the operation gate (#1131), with the query's registration
  /// key and how many chunks are done. Tests pause here, between two chunks.
  package var onUnloadedLiveQueryResultReloadChunkForTesting:
    (@Sendable (_ registrationKey: String, _ chunksDone: Int) async -> Void)? = nil
  var onLocalMutationSupersessionPreparedForTesting:
    (@Sendable (_ predecessorID: String, _ newcomerID: String) async -> Void)? = nil
  var onLocalMutationPersistedBeforeStorePublicationForTesting:
    (@Sendable (_ transactionID: String) async -> Void)? = nil
  /// Runs when a one-shot read finds SQLite ahead of the store's installed revisions, before it decides how to read.
  var onOneShotReadFoundSQLiteAheadForTesting: (@Sendable () async -> Void)? = nil
  var onServerApplyPreparedBeforeCommitForTesting:
    (@Sendable (_ planID: String) async -> Void)? = nil
  /// Runs after each server-apply attempt takes its seed and before it begins its plan; `operationGateHeld` is true
  /// when the attempt holds the operation gate, so a local write started here waits for it.
  var onServerApplySeedLoadedForTesting:
    (@Sendable (_ operationGateHeld: Bool) async -> Void)? = nil
  /// Runs after a server-apply attempt works out its restated results' retractions (`"retractions"`) or saves
  /// (`"saves"`) from the stored results; `operationGateHeld` is true when the attempt holds the operation gate (#1128).
  var onServerApplyRestatedResultsWorkedOutForTesting:
    (@Sendable (_ work: String, _ operationGateHeld: Bool) async -> Void)? = nil
  /// Runs after each attempt to record a refused write has loaded its component and before it commits;
  /// `operationGateHeld` is true for the exclusive attempt, so a local write started here would wait for it.
  package var onClaimedTerminalFailureLoadedForTesting:
    (@Sendable (_ operationGateHeld: Bool) async -> Void)? = nil
  package var onServerApplyCatchUpReplayedOutsideOperationGateForTesting:
    (@Sendable (_ appendedBodyCount: Int) async -> Void)? = nil
  package var onServerApplyCatchUpReplayedForTesting:
    (@Sendable (_ replayCount: Int, _ appendedBodyCount: Int) async -> Void)? = nil

  public init(
    appID: String,
    persistenceURL: URL,
    initialAttributes: [InstantAttribute] = [],
    deferredValueResidency: InstantDeferredValueResidencyPolicy = .none,
    now: @escaping @Sendable () -> InstantTimestamp = {
      InstantTimestamp(milliseconds: Int64((Date().timeIntervalSince1970 * 1000).rounded()))
    },
    makeID: @escaping @Sendable () -> String = { UUID().uuidString.lowercased() },
    refreshTokenVerifier: InstantRefreshTokenVerifier = .local,
    guestAuthenticator: InstantGuestAuthenticator = .local,
    magicCodeExchange: InstantMagicCodeExchange = .local,
    idTokenExchange: InstantIDTokenExchange = .local,
    oauthExchange: InstantOAuthExchange = .local,
    authTokenInvalidator: InstantAuthTokenInvalidator = .local,
    platformAppClient: InstantPlatformAppClient = .local,
    appBuilderCodeGenerator: AppBuilderCodeGeneratorClient = .local
  ) {
    self.init(
      appID: appID,
      apiURI: Self.defaultAPIURI,
      websocketURI: Self.defaultWebSocketURI,
      persistenceURL: persistenceURL,
      initialAttributes: initialAttributes,
      deferredValueResidency: deferredValueResidency,
      now: now,
      makeID: makeID,
      refreshTokenVerifier: refreshTokenVerifier,
      guestAuthenticator: guestAuthenticator,
      magicCodeExchange: magicCodeExchange,
      idTokenExchange: idTokenExchange,
      oauthExchange: oauthExchange,
      authTokenInvalidator: authTokenInvalidator,
      mutationTransport: .local,
      liveTransport: nil,
      liveShareContract: nil,
      platformAppClient: platformAppClient,
      appBuilderCodeGenerator: appBuilderCodeGenerator
    )
  }

  public init(
    appID: String,
    persistenceURL: URL,
    initialAttributes: [InstantAttribute],
    now: @escaping @Sendable () -> InstantTimestamp,
    makeID: @escaping @Sendable () -> String,
    refreshTokenVerifier: InstantRefreshTokenVerifier,
    guestAuthenticator: InstantGuestAuthenticator,
    magicCodeExchange: InstantMagicCodeExchange,
    idTokenExchange: InstantIDTokenExchange,
    oauthExchange: InstantOAuthExchange,
    authTokenInvalidator: InstantAuthTokenInvalidator,
    platformAppClient: InstantPlatformAppClient,
    appBuilderCodeGenerator: AppBuilderCodeGeneratorClient
  ) {
    self.init(
      appID: appID,
      persistenceURL: persistenceURL,
      initialAttributes: initialAttributes,
      deferredValueResidency: .none,
      now: now,
      makeID: makeID,
      refreshTokenVerifier: refreshTokenVerifier,
      guestAuthenticator: guestAuthenticator,
      magicCodeExchange: magicCodeExchange,
      idTokenExchange: idTokenExchange,
      oauthExchange: oauthExchange,
      authTokenInvalidator: authTokenInvalidator,
      platformAppClient: platformAppClient,
      appBuilderCodeGenerator: appBuilderCodeGenerator
    )
  }

  public init(
    appID: String,
    persistenceURL: URL,
    initialAttributes: [InstantAttribute],
    deferredValueResidency: InstantDeferredValueResidencyPolicy = .none,
    now: @escaping @Sendable () -> InstantTimestamp,
    makeID: @escaping @Sendable () -> String,
    refreshTokenVerifier: InstantRefreshTokenVerifier,
    magicCodeExchange: InstantMagicCodeExchange,
    idTokenExchange: InstantIDTokenExchange,
    oauthExchange: InstantOAuthExchange,
    authTokenInvalidator: InstantAuthTokenInvalidator,
    platformAppClient: InstantPlatformAppClient,
    appBuilderCodeGenerator: AppBuilderCodeGeneratorClient
  ) {
    self.init(
      appID: appID,
      persistenceURL: persistenceURL,
      initialAttributes: initialAttributes,
      deferredValueResidency: deferredValueResidency,
      now: now,
      makeID: makeID,
      refreshTokenVerifier: refreshTokenVerifier,
      guestAuthenticator: .local,
      magicCodeExchange: magicCodeExchange,
      idTokenExchange: idTokenExchange,
      oauthExchange: oauthExchange,
      authTokenInvalidator: authTokenInvalidator,
      platformAppClient: platformAppClient,
      appBuilderCodeGenerator: appBuilderCodeGenerator
    )
  }

  public init(
    appID: String,
    persistenceURL: URL,
    initialAttributes: [InstantAttribute] = [],
    deferredValueResidency: InstantDeferredValueResidencyPolicy = .none,
    now: @escaping @Sendable () -> InstantTimestamp = {
      InstantTimestamp(milliseconds: Int64((Date().timeIntervalSince1970 * 1_000).rounded()))
    },
    makeID: @escaping @Sendable () -> String = { UUID().uuidString.lowercased() },
    refreshTokenVerifier: InstantRefreshTokenVerifier = .local,
    guestAuthenticator: InstantGuestAuthenticator = .local,
    magicCodeExchange: InstantMagicCodeExchange = .local,
    idTokenExchange: InstantIDTokenExchange = .local,
    oauthExchange: InstantOAuthExchange = .local,
    authTokenInvalidator: InstantAuthTokenInvalidator = .local,
    liveShareContract: InstantLiveShareContract?,
    platformAppClient: InstantPlatformAppClient = .local,
    appBuilderCodeGenerator: AppBuilderCodeGeneratorClient = .local
  ) {
    self.init(
      appID: appID,
      apiURI: Self.defaultAPIURI,
      websocketURI: Self.defaultWebSocketURI,
      persistenceURL: persistenceURL,
      initialAttributes: initialAttributes,
      deferredValueResidency: deferredValueResidency,
      now: now,
      makeID: makeID,
      refreshTokenVerifier: refreshTokenVerifier,
      guestAuthenticator: guestAuthenticator,
      magicCodeExchange: magicCodeExchange,
      idTokenExchange: idTokenExchange,
      oauthExchange: oauthExchange,
      authTokenInvalidator: authTokenInvalidator,
      mutationTransport: .local,
      liveTransport: nil,
      liveShareContract: liveShareContract,
      platformAppClient: platformAppClient,
      appBuilderCodeGenerator: appBuilderCodeGenerator
    )
  }

  public init(
    appID: String,
    apiURI: URL = Self.defaultAPIURI,
    websocketURI: URL = Self.defaultWebSocketURI,
    firstPartyURL: URL? = nil,
    persistenceURL: URL,
    initialAttributes: [InstantAttribute] = [],
    deferredValueResidency: InstantDeferredValueResidencyPolicy = .none,
    now: @escaping @Sendable () -> InstantTimestamp = {
      InstantTimestamp(milliseconds: Int64((Date().timeIntervalSince1970 * 1000).rounded()))
    },
    makeID: @escaping @Sendable () -> String = { UUID().uuidString.lowercased() },
    refreshTokenVerifier: InstantRefreshTokenVerifier = .local,
    guestAuthenticator: InstantGuestAuthenticator = .local,
    magicCodeExchange: InstantMagicCodeExchange = .local,
    idTokenExchange: InstantIDTokenExchange = .local,
    oauthExchange: InstantOAuthExchange = .local,
    authTokenInvalidator: InstantAuthTokenInvalidator = .local,
    mutationTransport: InstantMutationTransportClient = .local,
    liveTransport: InstantLiveTransportClient? = nil,
    liveShareContract: InstantLiveShareContract? = nil,
    userCookieSyncClient: InstantUserCookieSyncClient = .live,
    platformAppClient: InstantPlatformAppClient = .local,
    appBuilderCodeGenerator: AppBuilderCodeGeneratorClient = .local
  ) {
    self.appID = appID
    self.apiURI = apiURI
    self.websocketURI = websocketURI
    self.firstPartyURL = firstPartyURL
    self.persistenceURL = persistenceURL
    self.initialAttributes = initialAttributes
    self.deferredValueResidency = deferredValueResidency
    self.now = now
    self.makeID = makeID
    self.refreshTokenVerifier = refreshTokenVerifier
    self.guestAuthenticator = guestAuthenticator
    self.magicCodeExchange = magicCodeExchange
    self.idTokenExchange = idTokenExchange
    self.oauthExchange = oauthExchange
    self.authTokenInvalidator = authTokenInvalidator
    self.mutationTransport = mutationTransport
    self.liveTransport = liveTransport
    self.autoConnectLiveTransport = false
    self.liveShareContract = liveShareContract
    self.userCookieSyncClient = userCookieSyncClient
    self.platformAppClient = platformAppClient
    self.appBuilderCodeGenerator = appBuilderCodeGenerator
    self.actorHopRecorder = nil
    self.isLocalOnly = false
  }

  public static func isValidAPIURI(_ url: URL) -> Bool {
    isValidEndpointURI(url, allowedSchemes: ["http", "https"])
  }

  public static func isValidWebSocketURI(_ url: URL) -> Bool {
    isValidEndpointURI(url, allowedSchemes: ["ws", "wss"])
  }

  private static func isValidEndpointURI(_ url: URL, allowedSchemes: Set<String>) -> Bool {
    guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
      let scheme = components.scheme?.lowercased(),
      allowedSchemes.contains(scheme),
      components.host?.isEmpty == false,
      components.query == nil,
      components.fragment == nil
    else {
      return false
    }
    return true
  }
}

private actor InstantAuthSessionObservers {
  private var continuations: [UUID: AsyncStream<InstantAuthSession?>.Continuation] = [:]
  /// The latest session published or seeded (#1132): `.some(nil)` signed out, `nil` not known yet.
  private var latest: InstantAuthSession??

  /// An observation that starts from the latest session, in this registry's turn; nil while none is known.
  func observeLatest() -> AsyncStream<InstantAuthSession?>? {
    guard let latest else { return nil }
    return observe(current: latest)
  }

  /// The session bootstrap read, unless a writer published one first.
  func seedLatest(_ session: InstantAuthSession?) {
    if latest == nil { latest = .some(session) }
  }

  func observe(current session: InstantAuthSession?) -> AsyncStream<InstantAuthSession?> {
    latest = .some(session)
    let id = UUID()
    let stream = AsyncStream<InstantAuthSession?>.makeStream(bufferingPolicy: .bufferingNewest(1))
    continuations[id] = stream.continuation
    stream.continuation.yield(session)
    stream.continuation.onTermination = { @Sendable _ in
      Task { await self.cancel(id: id) }
    }
    return stream.stream
  }

  func yield(_ session: InstantAuthSession?) {
    latest = .some(session)
    for continuation in continuations.values {
      continuation.yield(session)
    }
  }

  private func cancel(id: UUID) {
    continuations[id] = nil
  }
}

// SAFETY: upload cancellation state is protected by `lock`.
private final class InstantFileUploadProgressCancellation: @unchecked Sendable {
  private let lock = NSLock()
  private var isCancelled = false
  private var isFinished = false

  func cancel() {
    lock.withLock {
      guard !isFinished else { return }
      isCancelled = true
    }
  }

  func check() throws {
    if lock.withLock({ isCancelled }) {
      throw CancellationError()
    }
  }

  /// Linearizes one terminal publication against cancellation.
  func claimTerminalPublication() -> Bool {
    lock.withLock {
      guard !isCancelled, !isFinished else { return false }
      isFinished = true
      return true
    }
  }
}

/// Coalesces failed-mutation retry and local-write delivery requests into one
/// fair live-session pump.
///
/// Speech can commit several open-segment updates while one SQLite hydration
/// and WebSocket send is in flight. A task per write used to queue redundant
/// full-outbox hydrations behind the operation gate, delaying the next local
/// commit and temporarily retaining duplicate encoded transaction graphs. A
/// pump turn now admits at most one retry window and one delivery window before
/// yielding, so reconnect latency does not scale with durable queue depth.
private enum InstantRuntimeMutationDeliveryPumpPassResult: Sendable {
  case finished
  case continueImmediately
  case retryAfterFailure
}

/// What one turn of the delivery pump does (#653): a pass (retry window, claim, send), or the send of a window a write's
/// own save claimed.
private enum InstantRuntimeMutationDeliveryPumpWork: Sendable {
  case pass
  case claimedAtSave(InstantAutomaticOutboxTransportSelection)
}

private actor InstantRuntimeMutationDeliveryPump {
  private var isSuspended = false
  private var task: Task<Void, Never>?
  private var needsAnotherPass = false
  /// Whether a pass is running now: its claimed rows may not be on the wire yet (#653).
  private var isRunningPass = false
  /// Windows their writes' saves claimed (#653), queued under the operation gate in save order and sent in that order
  /// before the next pass.
  private var claimedAtSave: [InstantAutomaticOutboxTransportSelection] = []

  func isIdleForTesting() -> Bool {
    task == nil && !needsAnotherPass && claimedAtSave.isEmpty
  }

  func isSuspendedForTesting() -> Bool {
    isSuspended
  }

  /// Whether a write saved now may be claimed by its save (#653): no pass is running or waiting, so every row claimed
  /// before it is already on the wire, and the pump sends queued windows in the order they were saved.
  func acceptsClaimsAtSave() -> Bool {
    !isSuspended && !isRunningPass && !needsAnotherPass
  }

  /// Queues a window a write's save claimed. Called under the operation gate, so windows queue in save order (#653).
  /// A suspended pump queues nothing; the claim is released or expires as any claim does.
  func enqueueClaimedAtSave(_ selection: InstantAutomaticOutboxTransportSelection) -> Bool {
    guard !isSuspended else { return false }
    claimedAtSave.append(selection)
    return true
  }

  /// Takes every queued window. A pass calls this under the operation gate, before it claims, and sends them first: a
  /// pass that was already waiting for the gate when a write's save claimed it must not send a newer write before it.
  func takeClaimedAtSave() -> [InstantAutomaticOutboxTransportSelection] {
    defer { claimedAtSave.removeAll() }
    return claimedAtSave
  }

  func resume() {
    isSuspended = false
  }

  /// Starts the pump if it is not running. `pass` asks for a delivery pass; without it the pump only sends queued
  /// windows its writes' saves claimed (#653).
  func request(
    priority: TaskPriority? = nil,
    pass: Bool = true,
    sleep: @escaping @Sendable (UInt64) async throws -> Void,
    _ deliver: @escaping @Sendable (InstantRuntimeMutationDeliveryPumpWork) async
      -> InstantRuntimeMutationDeliveryPumpPassResult
  ) {
    guard !isSuspended else { return }
    if pass { needsAnotherPass = true }
    guard task == nil, needsAnotherPass || !claimedAtSave.isEmpty else { return }

    task = Task(priority: priority) { [weak self] in
      await self?.run(sleep: sleep, deliver)
    }
  }

  func suspend() {
    isSuspended = true
    needsAnotherPass = false
    claimedAtSave.removeAll()
    task?.cancel()
  }

  func waitUntilStopped() async {
    let task = task
    await task?.value
    self.task = nil
    needsAnotherPass = false
  }

  private func run(
    sleep: @escaping @Sendable (UInt64) async throws -> Void,
    _ deliver: @escaping @Sendable (InstantRuntimeMutationDeliveryPumpWork) async
      -> InstantRuntimeMutationDeliveryPumpPassResult
  ) async {
    var localFailureAttempt: UInt64 = 0
    pump: while !Task.isCancelled, !isSuspended, needsAnotherPass || !claimedAtSave.isEmpty {
      let work: InstantRuntimeMutationDeliveryPumpWork
      if claimedAtSave.isEmpty {
        needsAnotherPass = false
        isRunningPass = true
        work = .pass
      } else {
        work = .claimedAtSave(claimedAtSave.removeFirst())
      }
      let result = await deliver(work)
      isRunningPass = false
      switch result {
      case .finished:
        localFailureAttempt = 0

      case .continueImmediately:
        localFailureAttempt = 0
        needsAnotherPass = true
        await Task.yield()

      case .retryAfterFailure:
        // A local SQLite window failure is neither an empty outbox nor a socket
        // failure. Keep the healthy session open and retry this pump, with a
        // five-second maximum delay so failures stay loud and bounded.
        let delay: UInt64 = min(250 << min(localFailureAttempt, 4), 5_000)
        localFailureAttempt += 1
        do {
          try Task.checkCancellation()
          try await sleep(delay)
          needsAnotherPass = true
        } catch {
          break pump
        }
      }
    }
    task = nil
    if isSuspended {
      needsAnotherPass = false
      claimedAtSave.removeAll()
    }
  }
}

private enum InstantExplicitMutationTransportOutcome: Sendable {
  case response(InstantMutationTransportResponse)
  case failure(InstantError)
  case cancelled
}

private enum InstantExplicitMutationTransportRaceEvent: Sendable {
  case completed
  case timedOut
  case cancelled
  case renewalFailed(InstantError)
}

// SAFETY: `lock` protects the one-shot event and continuation. Resolution is
// synchronous so a close or caller cancellation can wake the exact operation
// in the same boundary that invokes the transport's synchronous abort handle.
private final class InstantExplicitMutationTransportRace: @unchecked Sendable {
  private let lock = NSLock()
  private var event: InstantExplicitMutationTransportRaceEvent?
  private var continuation:
    CheckedContinuation<InstantExplicitMutationTransportRaceEvent, Never>?

  func resolve(_ event: InstantExplicitMutationTransportRaceEvent) {
    let continuation = lock.withLock {
      () -> CheckedContinuation<InstantExplicitMutationTransportRaceEvent, Never>? in
      guard self.event == nil else { return nil }
      self.event = event
      defer { self.continuation = nil }
      return self.continuation
    }
    continuation?.resume(returning: event)
  }

  func firstEvent() async -> InstantExplicitMutationTransportRaceEvent {
    return await withCheckedContinuation { continuation in
      let pending = lock.withLock { () -> InstantExplicitMutationTransportRaceEvent? in
        if let existing = self.event {
          return existing
        }
        self.continuation = continuation
        return nil
      }
      if let pending {
        continuation.resume(returning: pending)
      }
    }
  }
}

// SAFETY: `lock` orders close/caller cancellation against late child-task
// installation. The transport abort is already idempotent, and no task handle
// is canceled while the lock is held.
private final class InstantExplicitMutationOperationCancellation: @unchecked Sendable {
  private let lock = NSLock()
  private let operation: InstantMutationTransportOperation
  private let race: InstantExplicitMutationTransportRace
  private var didCancel = false
  private var transportTask: Task<InstantExplicitMutationTransportOutcome, Never>?
  private var deadlineTask: Task<Void, Never>?

  init(
    operation: InstantMutationTransportOperation,
    race: InstantExplicitMutationTransportRace
  ) {
    self.operation = operation
    self.race = race
  }

  func installTransportTask(
    _ task: Task<InstantExplicitMutationTransportOutcome, Never>
  ) {
    let cancel = lock.withLock {
      transportTask = task
      return didCancel
    }
    if cancel { task.cancel() }
  }

  func installDeadlineTask(_ task: Task<Void, Never>) {
    let cancel = lock.withLock {
      deadlineTask = task
      return didCancel
    }
    if cancel { task.cancel() }
  }

  func cancel() {
    let tasks = lock.withLock { () -> (
      transport: Task<InstantExplicitMutationTransportOutcome, Never>?,
      deadline: Task<Void, Never>?
    )? in
      guard !didCancel else { return nil }
      didCancel = true
      return (transportTask, deadlineTask)
    }
    guard let tasks else { return }
    operation.abort()
    tasks.transport?.cancel()
    tasks.deadline?.cancel()
    race.resolve(.cancelled)
  }
}

private enum InstantExplicitMutationFlushCompletion: Sendable {
  case success(InstantMutationTransportFlushResult)
  case failure(InstantError)
  case cancelled
}

private enum InstantExplicitMutationDisposition: Sendable {
  case success(InstantMutationTransportFlushResult)
  case responseFailure(InstantError)
  case transportFailure(InstantError)
  case transportCancelled
}

/// Owns one public explicit flush independently from its waiting caller.
///
/// Cancellation latches before invoking the installed synchronous abort, and
/// a late installation immediately observes that latch. The owner retains the
/// task until transport, renewal, deadline, and exact-token disposition have
/// all completed.
// SAFETY: `lock` protects every mutable field and no closure or Task handle is
// invoked or awaited while the lock is held.
private final class InstantExplicitMutationFlushOwner: @unchecked Sendable {
  struct Handle: Sendable {
    fileprivate var token: UInt64?
    fileprivate var task: Task<InstantExplicitMutationFlushCompletion, Never>?

    func wait() async {
      _ = await task?.value
    }

    func completion() async -> InstantExplicitMutationFlushCompletion? {
      await task?.value
    }
  }

  private let lock = NSLock()
  private var nextToken: UInt64 = 0
  private var isSuspended = false
  private var running: Handle?
  private var didRequestCancellation = false
  private var cancellationOperation: (@Sendable () -> Void)?

  func start(
    _ operation: @escaping @Sendable (_ token: UInt64) async throws
      -> InstantMutationTransportFlushResult
  ) -> Handle? {
    lock.withLock {
      guard !isSuspended, running == nil else { return nil }
      nextToken &+= 1
      let token = nextToken
      let task = Task { [weak self] in
        let completion: InstantExplicitMutationFlushCompletion
        do {
          completion = .success(try await operation(token))
        } catch is CancellationError {
          completion = .cancelled
        } catch let error as InstantError {
          completion = .failure(error)
        } catch {
          completion = .failure(
            InstantError(
              code: .networkFailed,
              operation: "flush Instant mutation transport",
              message: String(describing: error),
              recovery: "Inspect the configured mutation transport and retry the bounded durable outbox window."
            )
          )
        }
        self?.finish(token: token)
        return completion
      }
      let handle = Handle(token: token, task: task)
      running = handle
      didRequestCancellation = false
      cancellationOperation = nil
      return handle
    }
  }

  func installCancellation(
    token: UInt64,
    _ operation: @escaping @Sendable () -> Void
  ) {
    let operationToRun = lock.withLock { () -> (@Sendable () -> Void)? in
      guard running?.token == token else { return operation }
      if didRequestCancellation { return operation }
      cancellationOperation = operation
      return nil
    }
    operationToRun?()
  }

  func cancel(_ handle: Handle) {
    cancel(token: handle.token, suspending: false)
  }

  func requestStop() -> Handle {
    let handle = lock.withLock {
      isSuspended = true
      return running ?? Handle(token: nil, task: nil)
    }
    cancel(token: handle.token, suspending: true)
    return handle
  }

  func resume() {
    lock.withLock { isSuspended = false }
  }

  var isIdle: Bool {
    lock.withLock { running == nil }
  }

  private func cancel(token: UInt64?, suspending: Bool) {
    let cancellation = lock.withLock { () -> (
      operation: (@Sendable () -> Void)?, task: Task<InstantExplicitMutationFlushCompletion, Never>?
    ) in
      if suspending { isSuspended = true }
      guard let token, running?.token == token else { return (nil, nil) }
      didRequestCancellation = true
      let operation = cancellationOperation
      cancellationOperation = nil
      return (operation, running?.task)
    }
    cancellation.operation?()
    cancellation.task?.cancel()
  }

  private func finish(token: UInt64) {
    lock.withLock {
      guard running?.token == token else { return }
      running = nil
      didRequestCancellation = false
      cancellationOperation = nil
    }
  }
}

/// Remembers when the delivery pump last saw each server frame still being applied make progress, so the runtime can
/// bound how long durable acknowledgement deadlines wait behind any single frame that has stopped (#296).
///
/// #1383: it timed a frame from its first sighting, so a slow frame that kept working was treated as stuck at 120 s. After
/// a relaunch with 4,344 pending writes, 30 `add-query-ok` frames passed the limit while they peeled and replayed the
/// queue; each expiry replaced the session, which dropped the frame, so the rebase never finished.
private actor InstantRuntimeAcknowledgementDeferral {
  private var frame: (sequence: UInt64, progress: UInt64, since: InstantTimestamp)?
  /// #1942: the open session's count of frames its applier took, when a pass first saw it at that count.
  private var delivery: (generation: Int, takenFrames: UInt64, since: InstantTimestamp)?
  /// #1942: when a pass first kept each write past its deadline, on the session generation it was kept on.
  private var keptLate: (generation: Int, since: [String: InstantTimestamp])?

  /// Milliseconds since the pump first saw this frame being applied, or since server applies last reported progress
  /// while it was (0 the first time, and whenever `progress` moved).
  func milliseconds(behindFrame sequence: UInt64, progress: UInt64, now: InstantTimestamp) -> Int64 {
    guard let frame, frame.sequence == sequence, frame.progress == progress else {
      self.frame = (sequence, progress, now)
      return 0
    }
    return max(0, now.milliseconds - frame.since.milliseconds)
  }

  func reset() {
    frame = nil
  }

  /// #1942: how a pass's claim treats the claims past their deadline, and how long ago the pump last saw the session's
  /// applier take a frame. They are kept, `interval` past the claim, while that was under `interval` ago, except while a
  /// write kept for `limit` or longer is still late. The count is read at each pass, so a frame counts from the pass that
  /// first sees it: a session that went quiet is replaced one or two intervals after its last frame.
  func lateClaimKeep(
    generation: Int,
    takenFrames: UInt64,
    now: InstantTimestamp,
    interval: Int64,
    limit: Int64
  ) -> (keep: InstantLateClaimKeep?, quietMilliseconds: Int64) {
    if delivery?.generation != generation || delivery?.takenFrames != takenFrames {
      delivery = (generation, takenFrames, now)
    }
    if keptLate?.generation != generation {
      keptLate = (generation, [:])
    }
    let quiet = max(0, now.milliseconds - (delivery?.since.milliseconds ?? now.milliseconds))
    guard quiet < interval else { return (nil, quiet) }
    let givenUp = (keptLate?.since ?? [:]).filter { now.milliseconds - $0.value.milliseconds >= limit }.keys
    return (InstantLateClaimKeep(milliseconds: interval, givenUpMutationIDs: Set(givenUp)), quiet)
  }

  /// #1942: records the writes a claim kept past their deadline, earliest first, and returns how long the pump has kept
  /// the earliest. Writes it gave up on are forgotten: their claims expire and the session is replaced, and a write kept
  /// again on the next session gets a fresh limit. A write answered since it was kept is forgotten after twice `limit`.
  func noteLateClaims(kept: [String], givenUp: [String], now: InstantTimestamp, limit: Int64) -> Int64 {
    guard var state = keptLate else { return 0 }
    guard givenUp.isEmpty else {
      for mutationID in givenUp { state.since[mutationID] = nil }
      keptLate = state
      return 0
    }
    for mutationID in kept where state.since[mutationID] == nil {
      state.since[mutationID] = now
    }
    state.since = state.since.filter { now.milliseconds - $0.value.milliseconds <= 2 * limit }
    keptLate = state
    return kept.first.flatMap { state.since[$0] }.map { max(0, now.milliseconds - $0.milliseconds) } ?? 0
  }
}

private actor InstantRuntimeMutationDeadlineWake {
  private var task: Task<Void, Never>?
  /// The earliest deadline asked for since the last request without one: when a pass must run.
  private var deadlineMilliseconds: Int64?
  /// When the task wakes next. It may be earlier than `deadlineMilliseconds`: it then sleeps on (#1142).
  private var sleepingUntilMilliseconds: Int64?
  private var generation = 0
  /// Tasks this wake started (#1142), for the tests that count a write's tasks.
  private var startedTaskCount = 0

  func startedTaskCountForTesting() -> Int {
    startedTaskCount
  }

  /// Asks for a pass at `deadlineMilliseconds`, or for none with `nil`.
  ///
  /// #1142: a request without a deadline (an acknowledgement that left no claim waiting) no longer cancels the sleeping
  /// task, and a later deadline keeps it: the task wakes at its time, sleeps on to the deadline that still stands, or
  /// ends when none does. Each send started a task sleeping about 6 s and each acknowledgement cancelled it, one task
  /// and one timer a write; a recording's writes now share one about every 6 s. A pass still runs at the earliest
  /// deadline asked for since the last request without one, as before.
  func request(
    deadlineMilliseconds: Int64?,
    now: @escaping @Sendable () -> InstantTimestamp,
    sleep: @escaping @Sendable (UInt64) async throws -> Void,
    wake: @escaping @Sendable () async -> Void
  ) {
    guard let deadlineMilliseconds else {
      self.deadlineMilliseconds = nil
      return
    }
    self.deadlineMilliseconds = min(self.deadlineMilliseconds ?? deadlineMilliseconds, deadlineMilliseconds)
    if task != nil, let sleepingUntil = sleepingUntilMilliseconds, sleepingUntil <= deadlineMilliseconds {
      return
    }
    generation += 1
    let generation = generation
    sleepingUntilMilliseconds = deadlineMilliseconds
    task?.cancel()
    startedTaskCount += 1
    task = Task { [weak self] in
      var until = deadlineMilliseconds
      while true {
        do {
          try await sleep(UInt64(max(0, until - now().milliseconds)))
          try Task.checkCancellation()
        } catch {
          await self?.end(generation: generation)
          return
        }
        guard let self else { return }
        switch await self.next(generation: generation, now: now().milliseconds, sleptUntil: until) {
        case .stop:
          return
        case .fire:
          await wake()
          return
        case let .sleep(nextUntil):
          until = nextUntil
        }
      }
    }
  }

  private enum Next {
    case stop
    case fire
    case sleep(Int64)
  }

  /// What the task does when it wakes at `now`, after sleeping for `sleptUntil`: nothing when no deadline stands,
  /// sleep on to a deadline later than the one it slept for, or run a pass. A sleep that ended before its time (a test's
  /// clock) runs the pass, as before, so the task never spins.
  private func next(generation: Int, now: Int64, sleptUntil: Int64) -> Next {
    guard generation == self.generation else { return .stop }
    guard let deadline = deadlineMilliseconds else {
      end(generation: generation)
      return .stop
    }
    if deadline > now, deadline > sleptUntil {
      sleepingUntilMilliseconds = deadline
      return .sleep(deadline)
    }
    end(generation: generation)
    deadlineMilliseconds = nil
    return .fire
  }

  private func end(generation: Int) {
    guard generation == self.generation else { return }
    task = nil
    sleepingUntilMilliseconds = nil
  }
}

private struct InstantSharedRootWriteTarget: Hashable, Sendable {
  var namespace: String?
  var id: String
}

private struct InstantAppliedServerTransaction: Sendable {
  var transaction: InstantStoreTransaction
  var application: InstantServerTransactionApplicationResult
  var confirmedMutation: PendingMutation?
  var mergedAttributeCount: Int
}

/// The revisions a server apply's restated results were worked out at (#1128): their retractions and saves read only
/// the stored results and the attributes, so a retry at the same two reuses them.
struct InstantServerApplyRestatedRevisions: Equatable, Sendable {
  var queryResult: Int64
  var attribute: Int64
}

/// One revision-qualified hot-store snapshot used for a server-apply attempt.
///
/// Capturing the durable revisions and the in-memory store under the same
/// operation-gate ownership prevents a slow refresh from adopting an older
/// persistence snapshot after a newer local write has already published.
private struct InstantServerApplySeed: Sendable {
  var state: InstantPersistenceState
  var preparedStore: PreparedStoreMutation
}

/// Where a server-apply attempt found that something it planned against had moved, so the apply ran again (#1494).
/// The gate-held event names each earlier attempt's stage in order; the exercises counted retried frames, not why.
enum InstantServerApplyStaleStage: String, Sendable {
  /// The restated results' retractions or saves, or the retractions' protection, found a revision moved.
  case planningReads
  /// The reduction's context found a revision moved.
  case reductionContext
  /// Optimistic effects were normalized while planning, so the retractions' protection is worked out again.
  case normalization
  /// The plan's revisions are not the seed's.
  case planRevisions
  /// A row of a page the reverse pass read had changed.
  case reversePage
  /// A row of a page the forward pass read had changed.
  case forwardPage
  /// A receipt patch's row left the plan.
  case receiptPatches
  /// The catch-up found the outbox moved in a way it does not replay, or reached its replay limit.
  case catchUp
  /// The commit found a planned row or a revision moved.
  case commit
}

/// What the reduction reads for one apply's facts, worked out from the facts and the seed's store alone (#1494), so
/// the read can share the persistence turn of the planning reads.
private enum InstantServerApplyReductionRequest: Sendable {
  /// A fact the reduction cannot classify; it reads nothing.
  case unsupported
  /// The facts name no slot, so they apply as they are.
  case noSlots
  case context(InstantServerApplyReductionContextRequest)
}

/// The arguments of `SQLitePersistenceStore.loadServerApplyReductionContext` for one apply's facts.
private struct InstantServerApplyReductionContextRequest: Sendable {
  var slots: [String: Set<String>]
  var writeKeyNames: [String: [String]]
  var reverseLinkSlots: Set<InstantVisibleWriteKey>
  var absentEntityIDs: Set<String>
  var emptySlots: [String: Set<String>]
  /// For each entity of `emptySlots` in a namespace a delete can cascade into, the namespaces whose deletes can reach it
  /// (#1756).
  var cascadeSources: [String: Set<String>] = [:]

  /// The context, at the revisions `state` was read at.
  func load(
    in persistence: isolated SQLitePersistenceStore,
    state: InstantPersistenceState,
    processedTransactionID: String
  ) throws -> InstantServerApplyReductionLoad {
    try persistence.loadServerApplyReductionContext(
      slots: slots,
      writeKeyNames: writeKeyNames,
      reverseLinkSlots: reverseLinkSlots,
      absentEntityIDs: absentEntityIDs,
      emptySlots: emptySlots,
      cascadeSources: cascadeSources,
      processedTransactionID: processedTransactionID,
      expectedStoreRevision: state.storeRevision,
      expectedAttributeRevision: state.attributeRevision,
      expectedOutboxRevision: state.outboxRevision,
      expectedQueryResultRevision: state.queryResultRevision
    )
  }
}

/// A server apply's planning turn on the persistence actor (#1494): its reads, and, when they were current, the frame's
/// operations with the retractions protected ahead of them, their footprint and the reduction's read.
private struct InstantServerApplyPlanningTurn: Sendable {
  struct Planned: Sendable {
    var operations: [InstantTripleOperation]
    var footprint: InstantServerApplyFootprint
    /// Nil when the reduction does not run for this footprint.
    var reductionRequest: InstantServerApplyReductionRequest?
    var reductionContext: InstantServerApplyReductionLoad?
  }

  var reads: InstantServerApplyPlanningReads
  var planned: Planned?
}

/// What one server-apply attempt planned, carried out of the part that may hold the operation gate (#932).
private struct InstantServerApplyAttemptPlan: Sendable {
  var seed: InstantServerApplySeed
  var authoritativeTransaction: InstantStoreTransaction
  var reportedAuthoritativeTransaction: InstantStoreTransaction
  var changedMergedAttributes: [InstantAttribute]
  var preparedQueryResults: [InstantPreparedLiveQueryResultSave]?
  var receiptPatches: [String: [InstantTriple]]
  var failureSplice: InstantServerApplyFailureSplice
  /// "reduced", or why the attempt peels and replays its whole component, for the gate-held event.
  var reductionPath: String
  /// The attribute of the fact that declined the reduction, when one fact decided it (#1270).
  var reductionDeclinedAttributeID: String?
  var plan: InstantServerApplyPlan
  /// The plan's first reverse body page, read in the plan's own turn (#1494).
  var firstReversePage: InstantServerApplyBodyPage?
}

/// The outcome of one attempt to record a server refusal of a claimed write.
private enum InstantClaimedTerminalFailureAttempt: Sendable {
  /// Recorded, already terminal, or no longer this runtime's claim.
  case finished(PendingMutation?)
  /// The outbox or store moved under the attempt; try again.
  case retry
}

private enum InstantServerApplyCatchUpLimits {
  /// One already-large tail may be copied to SQLite staging under the gate and
  /// replayed page-by-page after local admission resumes. One final pass keeps
  /// admission frozen through its page-bounded replay. If another Runtime still
  /// appends after that forced drain, this plan falls back to a fresh bounded
  /// attempt instead of holding `serverApplyGate` forever.
  static let maximumBodyCountWhileHoldingOperationGate = 50
  static let maximumBodyBytesWhileHoldingOperationGate = 1_024 * 1_024
  static let maximumOutsideOperationGateReplayCount = 1
  static let maximumReplayCountPerPlan = maximumOutsideOperationGateReplayCount + 1
}

/// When server apply last took the operation gate, and when each part of its commit ended, so a
/// slow apply names the part that kept local writes queued (#277).
///
/// Upstream has no such gate: `Reactor.js` `pushOps` (line 1509) records and sends a mutation
/// without waiting on server results, and `refresh-ok` (line 725) rebuilds each query's store and
/// layers pending mutations on at read time (`_applyOptimisticUpdates`). This runtime keeps both in
/// one SQLite outbox, so server apply shares `operationGate` with `transact`, and the part it holds
/// must stay small, never proportional to the pending tail.
struct InstantServerApplyGateTimeline: Sendable {
  var enteredAt: ContinuousClock.Instant
  var catchUpEndedAt: ContinuousClock.Instant?
  var commitEndedAt: ContinuousClock.Instant?
  var publishEndedAt: ContinuousClock.Instant?
  var patchEndedAt: ContinuousClock.Instant?

  /// Milliseconds per part, in order: catch up, commit, publish, patch, finish.
  func phaseMilliseconds(endedAt: ContinuousClock.Instant) -> [(name: String, milliseconds: Int)] {
    let catchUp = catchUpEndedAt ?? endedAt
    let commit = commitEndedAt ?? catchUp
    let publish = publishEndedAt ?? commit
    let patch = patchEndedAt ?? publish
    return [
      ("catchUp", Self.milliseconds(from: enteredAt, to: catchUp)),
      ("commit", Self.milliseconds(from: catchUp, to: commit)),
      ("publish", Self.milliseconds(from: commit, to: publish)),
      ("patch", Self.milliseconds(from: publish, to: patch)),
      ("finish", Self.milliseconds(from: patch, to: endedAt)),
    ]
  }

  static func milliseconds(from start: ContinuousClock.Instant, to end: ContinuousClock.Instant) -> Int {
    let duration = start.duration(to: end)
    return Int(duration.components.seconds * 1_000 + duration.components.attoseconds / 1_000_000_000_000_000)
  }
}

/// One stall's length passed while a one-shot read still waited for its answer (#1796).
private struct InstantLiveQueryAnswerStillOwed: Error {}

/// One prune batch's hold of the server-apply and operation gates, by phase (#1129).
struct InstantPruneBatchTiming: Sendable, Equatable {
  struct Phase: Sendable, Equatable {
    var name: String
    var milliseconds: Int
  }

  /// From the batch's first phase to its last one's end, with both gates held.
  var heldMilliseconds: Int
  /// Each phase once, in the order the batch first entered it; a phase entered again (a choice gone stale) adds up.
  var phases: [Phase]

  /// The phases as one line, such as `choose 12 ms, apply 4,310 ms`.
  var phasesDescription: String {
    phases.map { "\($0.name) \($0.milliseconds) ms" }.joined(separator: ", ")
  }

  /// The phase that took longest, the first of equals.
  var slowestPhase: Phase? {
    phases.reduce(nil) { slowest, phase in
      guard let slowest, slowest.milliseconds >= phase.milliseconds else { return phase }
      return slowest
    }
  }
}

/// Names each phase of one prune batch in its gates' holder phase, so a stall or wait report says which part held them,
/// and times it (#1129). On 2026-11-04 a Mac's batches held the server-apply gate 4.5-13.1 s each with every live
/// refresh behind them, and a phone's held a recording's first write 1.25 s, while a batch still releases at most 1,000
/// facts: some phase stopped following the batch's size, and no report named it.
// SAFETY: `lock` guards `current` and `spent`. One batch's task calls `begin` and `finish` in order.
final class InstantPruneBatchPhases: @unchecked Sendable {
  private let lock = NSLock()
  private let gates: [AsyncSerialGate]
  private let now: @Sendable () -> ContinuousClock.Instant
  private var startedAt: ContinuousClock.Instant?
  private var current: (name: String, startedAt: ContinuousClock.Instant)?
  private var spent: [(name: String, duration: Duration)] = []

  init(gates: [AsyncSerialGate], now: @escaping @Sendable () -> ContinuousClock.Instant = { ContinuousClock.now }) {
    self.gates = gates
    self.now = now
  }

  /// Ends the phase running now and starts `name`, which every gate's report names until the next one.
  func begin(_ name: String) {
    let instant = now()
    lock.withLock {
      if startedAt == nil { startedAt = instant }
      endCurrentLocked(at: instant)
      current = (name, instant)
    }
    for gate in gates { gate.markHolderPhase(name) }
  }

  /// Ends the last phase and returns the batch's timing.
  func finish() -> InstantPruneBatchTiming {
    let instant = now()
    return lock.withLock {
      endCurrentLocked(at: instant)
      let start = startedAt ?? instant
      return InstantPruneBatchTiming(
        heldMilliseconds: InstantServerApplyGateTimeline.milliseconds(from: start, to: instant),
        phases: spent.map {
          InstantPruneBatchTiming.Phase(
            name: $0.name,
            milliseconds: InstantServerApplyGateTimeline.milliseconds(from: start, to: start + $0.duration)
          )
        }
      )
    }
  }

  private func endCurrentLocked(at instant: ContinuousClock.Instant) {
    guard let current else { return }
    self.current = nil
    let duration = current.startedAt.duration(to: instant)
    if let index = spent.firstIndex(where: { $0.name == current.name }) {
      spent[index].duration += duration
    } else {
      spent.append((current.name, duration))
    }
  }
}

private actor InstantLiveQueryAcknowledgementState {
  private enum Outcome: Sendable {
    case acknowledged
    case rejected(InstantError)
  }

  private var revisions: [String: Int] = [:]
  private var outcomes: [String: (revision: Int, outcome: Outcome)] = [:]
  private var waiters: [String: [UUID: AsyncThrowingStream<Void, Error>.Continuation]] = [:]
  /// One counter for every key (#541): a key forgotten and answered again still moves past a revision read before.
  private var lastRevision = 0

  func revision(for key: String) -> Int {
    revisions[key, default: 0]
  }

  /// How many keys the state remembers (#541).
  var keyCount: Int { Set(revisions.keys).union(outcomes.keys).count }

  /// Forgets `key` once its last registration ended (#541), unless a one-shot read still waits on it. The state kept an
  /// entry for every key a session ever registered; an answer that lands after the query ended is dropped before it is
  /// recorded (`endedOneShotQueries`, the live session's own check), so nothing reads the entry again.
  func forget(key: String) {
    guard waiters[key]?.isEmpty ?? true else { return }
    waiters[key] = nil
    revisions[key] = nil
    outcomes[key] = nil
  }

  func record(key: String) {
    lastRevision += 1
    revisions[key] = lastRevision
    outcomes[key] = (lastRevision, .acknowledged)
    let continuations = waiters.removeValue(forKey: key).map { Array($0.values) } ?? []
    for continuation in continuations {
      continuation.yield(())
      continuation.finish()
    }
  }

  func reject(key: String, error: InstantError) {
    lastRevision += 1
    revisions[key] = lastRevision
    outcomes[key] = (lastRevision, .rejected(error))
    let continuations = waiters.removeValue(forKey: key).map { Array($0.values) } ?? []
    for continuation in continuations {
      continuation.finish(throwing: error)
    }
  }

  func wait(for key: String, after observedRevision: Int) async throws {
    if revisions[key, default: 0] > observedRevision {
      if let outcome = outcomes[key], outcome.revision > observedRevision {
        try resolve(outcome.outcome)
      }
      return
    }
    let id = UUID()
    let stream = AsyncThrowingStream<Void, Error>(bufferingPolicy: .bufferingNewest(1)) {
      continuation in
      if revisions[key, default: 0] > observedRevision {
        if let outcome = outcomes[key], outcome.revision > observedRevision {
          switch outcome.outcome {
          case .acknowledged:
            continuation.yield(())
            continuation.finish()
          case let .rejected(error):
            continuation.finish(throwing: error)
          }
        } else {
          continuation.yield(())
          continuation.finish()
        }
      } else {
        waiters[key, default: [:]][id] = continuation
        continuation.onTermination = { @Sendable _ in
          Task {
            await self.cancelWaiter(key: key, id: id)
          }
        }
      }
    }
    var iterator = stream.makeAsyncIterator()
    _ = try await iterator.next()
  }

  private func resolve(_ outcome: Outcome) throws {
    if case let .rejected(error) = outcome {
      throw error
    }
  }

  private func cancelWaiter(key: String, id: UUID) {
    waiters[key]?[id] = nil
    if waiters[key]?.isEmpty == true {
      waiters[key] = nil
    }
  }
}

// SAFETY: `lock` protects every read and write of the cadence counter.
private final class InstantQueryCachePruningCadence: @unchecked Sendable {
  private let lock = NSLock()
  private var writesSinceLastPrune = 0

  func shouldPrune(afterSuccessfulWriteWithInterval interval: Int) -> Bool {
    lock.lock()
    defer { lock.unlock() }
    let interval = max(1, interval)
    if writesSinceLastPrune >= interval - 1 {
      writesSinceLastPrune = 0
      return true
    }
    writesSinceLastPrune += 1
    return false
  }
}

// SAFETY: `lock` protects every access to the mutable replacement counter.
private final class InstantRuntimeStoreAdoptionMetrics: @unchecked Sendable {
  private let lock = NSLock()
  private var storeSnapshotReplacementCount = 0

  func reset() {
    lock.lock()
    storeSnapshotReplacementCount = 0
    lock.unlock()
  }

  func recordStoreSnapshotReplacement() {
    lock.lock()
    storeSnapshotReplacementCount += 1
    lock.unlock()
  }

  func currentStoreSnapshotReplacementCount() -> Int {
    lock.lock()
    defer { lock.unlock() }
    return storeSnapshotReplacementCount
  }
}

// SAFETY: `lock` protects every access to the revisions installed in the hot
// `InstantStore` actor. The scalar pair lets persistence distinguish its own
// memory-cache revision from the revision this runtime has actually adopted.
private final class InstantRuntimeInstalledStoreRevisions: @unchecked Sendable {
  private let lock = NSLock()
  private var storeRevision: Int64
  private var attributeRevision: Int64

  init(storeRevision: Int64, attributeRevision: Int64) {
    self.storeRevision = storeRevision
    self.attributeRevision = attributeRevision
  }

  func snapshot() -> (store: Int64, attributes: Int64) {
    lock.lock()
    defer { lock.unlock() }
    return (storeRevision, attributeRevision)
  }

  func install(storeRevision: Int64, attributeRevision: Int64) {
    lock.lock()
    self.storeRevision = storeRevision
    self.attributeRevision = attributeRevision
    lock.unlock()
  }
}

private actor InstantAutomaticMutationRetryReservations {
  private var ownerCountsByMutationID: [String: Int] = [:]

  func reserve(_ mutationID: String) {
    ownerCountsByMutationID[mutationID, default: 0] += 1
  }

  func release(_ mutationID: String) {
    guard let ownerCount = ownerCountsByMutationID[mutationID] else { return }
    if ownerCount == 1 {
      ownerCountsByMutationID[mutationID] = nil
    } else {
      ownerCountsByMutationID[mutationID] = ownerCount - 1
    }
  }

  func contains(_ mutationID: String) -> Bool {
    ownerCountsByMutationID[mutationID] != nil
  }

  func snapshot() -> Set<String> {
    Set(ownerCountsByMutationID.keys)
  }
}

/// A local write committed under the operation gate, and the publication that refreshes its observers after the gate's
/// release (#473).
private struct InstantLocalWriteCommit: Sendable {
  var result: InstantStoreMutationResult
  var publication: InstantStorePublicationTicket?
  /// Whether the save claimed the write and queued it on the delivery pump (#653), so no pass is needed to send it.
  var claimedAtSave = false
}

/// When a local write takes its place in the outbox, and the time its facts carry (#1648).
///
/// Delivery sends the outbox in `(createdAt, id)` order, and a transaction id is usually random, so two writes with one
/// `createdAt` go out in either order. Upstream Reactor.js `pushOps` numbers each mutation `max(order) + 1` as it is
/// made; here a write is numbered as it enters the operation gate, where writes are serialized, by a time past the
/// outbox tail.
package enum InstantLocalWriteCreation: Equatable, Sendable {
  /// `max(now, tail + 1)`, under the gate. The facts keep the times the caller built them with.
  case afterOutboxTail
  /// As ``afterOutboxTail``, and every fact the write asserts or retracts carries that time. The typed API builds its
  /// facts with the write's own time, so the visible-write filter and the same-entity supersession, which compare
  /// facts' times, see the order delivery uses.
  case afterOutboxTailStampingFacts
  /// The caller's time, kept exactly: tests, replays and imports that order their own writes. A tie goes by id.
  case explicit(InstantTimestamp)

  var explicitTime: InstantTimestamp? {
    if case let .explicit(time) = self { time } else { nil }
  }
}

public final class InstantRuntime: Sendable {
  public static let selectedAppIDMetadataKey = "cli.selected_app_id"
  public static let cookieSyncLastUpdatedMetadataKey = "lastSyncedUserCookie"
  public static let cookieSyncIntervalMilliseconds: Int64 = 24 * 60 * 60 * 1000
  private static let authUsersNamespace = "$users"
  public let configuration: InstantRuntimeConfiguration
  public let store: InstantStore
  public let persistence: SQLitePersistenceStore
  let outbox: InstantOutbox
  private let authSessionObservers = InstantAuthSessionObservers()
  private let connectionStatusObservers =
    InstantSnapshotObservers<String, InstantConnectionStatus>(keepsLatest: true)
  /// The SQLite half of the connection status as the last status computed under the operation gate read it, or nil
  /// before the first and after one that could not be read (#1132). Every writer of those rows computes a status under
  /// the gate, so `connectionStatus()` answers from this with the live session's state read now, waiting for neither
  /// the gate nor a write in SQLite; it queued on the gate for six reads, 1,815 ms p99 behind a prune in #1074's
  /// recording exercise.
  private let latestConnectionStatusInputs = OSAllocatedUnfairLock<InstantConnectionStatusInputs?>(initialState: nil)
  private let mutationLifecycleObservers =
    InstantSnapshotObservers<String, InstantMutationLifecycleEvent>()
  private let roomPresenceObservers =
    InstantSnapshotObservers<InstantRoomPresenceObservationKey, [InstantRoomPresenceMember]>()
  private let roomTopicObservers =
    InstantSnapshotObservers<InstantRoomTopicObservationKey, [InstantRoomTopicMessage]>()
  private let storedFilesObservers =
    InstantSnapshotObservers<InstantStoredFilesObservationKey, [InstantStoredFile]>()
  private let storageTransport: InstantStorageTransportClient?
  private let streamFileTransport: InstantStreamFileTransportClient
  private let streamChunksObservers =
    InstantSnapshotObservers<InstantStreamChunksObservationKey, [InstantStreamChunk]>()
  private let streamContentObservers = InstantStreamContentObservers()
  private let sharesObservers =
    InstantSnapshotObservers<InstantSharesObservationKey, [InstantShareSnapshot]>()
  /// Named for the runtime's app, so a report says whose gate waited when two runtimes share a process.
  private let operationGate: AsyncSerialGate
  // Server refresh preparation can page through a large query result. Keep
  // those preparations serial without holding the operation gate that protects
  // local writes. The final revision-checked transition acquires
  // `operationGate`, catches up a proven append-only optimistic tail, and
  // rejects every other concurrent state change as stale.
  private let serverApplyGate = AsyncSerialGate(label: "server-apply")
  private let authPromotionGate = AsyncSerialGate(label: "auth-promotion")
  private let connectionGate = AsyncSerialGate(label: "connection")
  private let mutationFlushGate = AsyncSerialGate(label: "mutation-flush")
  private let queryCachePruningCadence = InstantQueryCachePruningCadence()
  private let liveQueryResultPruningCadence = InstantQueryCachePruningCadence()
  private let liveSession = InstantRuntimeLiveSession()
  /// The in-memory counters behind ``connectionHealth()`` (#482).
  private let connectionHealthRecorder = InstantConnectionHealthRecorder()
  /// The server's newest rate limit on the open socket, until it answers an operation again (#2037). One small value
  /// for one load or store, as the health recorder's counters.
  private let rateLimit = OSAllocatedUnfairLock<InstantConnectionFailure?>(initialState: nil)
  private let liveQueryResultState = InstantLiveQueryResultState()
  /// The live queries whose registration is loading a closed result back, which the prune keeps (#1131).
  private let liveQueryRegistrations = InstantLiveQueryRegistrations()
  private let endedOneShotQueries = InstantEndedOneShotQueries()
  /// The attribute context of the latest live refresh, reused across frames that share the session's attrs (#303).
  private let liveRefreshAttributeContexts = InstantLiveRefreshAttributeContextCache()
  private let liveQueryAcknowledgements = InstantLiveQueryAcknowledgementState()
  /// The answers reads of the server's own rows wait on (#696).
  private let serverAnswerCaptures = InstantServerAnswerCaptures()
  /// Each live query's latest server error, delivered to its observers without ending them (#360).
  private let liveQueryErrors = InstantLiveQueryErrors()
  /// A live runtime's room presence, in memory (#461). A runtime without a live transport keeps it in SQLite.
  private let roomPresenceState = InstantRuntimeRoomPresence()
  /// The signed-in user id for room calls, so they never read the auth session from SQLite (#461).
  private let roomAuthUserID = InstantRoomAuthUserIDCache()
  /// A live runtime's room topic messages, in memory and bounded (#461). A runtime without a live transport keeps them
  /// in SQLite.
  private let roomTopicsState = InstantRuntimeRoomTopics()
  private let automaticLiveConnectionTaskOwner = InstantRuntimeExactTaskOwner()
  private let startupCookieSyncTaskOwner = InstantRuntimeExactTaskOwner()
  /// The cadence prune's task, off the frame applier (#1129).
  private let cadencePruneOwner = InstantRuntimeExactTaskOwner()
  /// The residency sweep's task, and the entities it may release from memory (#1145).
  private let residencySweepOwner = InstantRuntimeExactTaskOwner()
  private let residencySweep = InstantResidencySweepState()
  /// The candidates one hold of the gates decides (#1145).
  private static let residencySweepBatchEntityCount = 500
  private let reconnectController = InstantRuntimeReconnectController()
  /// Watches an open socket that may be on an expensive network for a route that is not expensive (#1237).
  private let liveRouteWatcherOwner = InstantRuntimeExactTaskOwner()
  /// When the live socket last moved to a route that is not expensive (#1237): at most one move a minute.
  private let lastLiveRouteMove = OSAllocatedUnfairLock<ContinuousClock.Instant?>(initialState: nil)
  private let mutationDeliveryPump = InstantRuntimeMutationDeliveryPump()
  /// Brings the server's copy of each stream this device writes up to date after a connection opens (#329).
  private let streamWriterCatchUpOwner = InstantRuntimeExactTaskOwner()
  private let explicitMutationFlushOwner = InstantExplicitMutationFlushOwner()
  private let mutationDeadlineWake = InstantRuntimeMutationDeadlineWake()
  /// Names this runtime's process and launch, so that a later launch can tell that this one has ended (#990).
  private let automaticDeliveryClaimantID: String
  private let acknowledgementDeferral = InstantRuntimeAcknowledgementDeferral()
  /// #1383: how much work server applies have done (attempts, staged body pages, commits), so the acknowledgement
  /// deferral can tell a slow frame, which keeps adding to it, from a stuck one, which does not.
  private let serverApplyProgress = OSAllocatedUnfairLock<UInt64>(initialState: 0)
  private let automaticMutationRetryReservations = InstantAutomaticMutationRetryReservations()
  /// Writes the server answered with a transient error, and the delivery pause they started (#376).
  private let mutationServerErrorBackoff = InstantMutationServerErrorBackoffState()
  /// Refused writes parked behind later writes in flight that cover them (library-78, item 3).
  private let parkedRefusals = InstantParkedRefusals()
  /// Ends the wait of refused re-sends parked for a server result (#441).
  private let parkedRefusalServerResultWake = InstantRuntimeMutationDeadlineWake()
  private let storeAdoptionMetrics = InstantRuntimeStoreAdoptionMetrics()
  private let installedStoreRevisions: InstantRuntimeInstalledStoreRevisions

  private init(
    configuration: InstantRuntimeConfiguration,
    store: InstantStore,
    outbox: InstantOutbox,
    persistence: SQLitePersistenceStore,
    storageTransport: InstantStorageTransportClient?,
    streamFileTransport: InstantStreamFileTransportClient,
    storeRevision: Int64,
    attributeRevision: Int64
  ) {
    self.configuration = configuration
    self.automaticDeliveryClaimantID = configuration.outboxClaimantProcess.claimantID(
      runtimeID: UUID().uuidString.lowercased()
    )
    self.operationGate = AsyncSerialGate(
      label: "operation",
      owner: configuration.appID,
      timeline: configuration.operationGateTimeline
    )
    self.store = store
    self.outbox = outbox
    self.persistence = persistence
    self.storageTransport = storageTransport
    self.streamFileTransport = streamFileTransport
    self.installedStoreRevisions = InstantRuntimeInstalledStoreRevisions(
      storeRevision: storeRevision,
      attributeRevision: attributeRevision
    )
  }

  /// How many live refreshes built their attribute context instead of reusing the previous frame's (#303).
  package func liveRefreshAttributeContextBuildCountForTesting() -> Int {
    liveRefreshAttributeContexts.buildCount
  }

  /// How many live refreshes compared their attrs value by value with the cached context's (#2554).
  package func liveRefreshAttributeContextValueComparisonCountForTesting() -> Int {
    liveRefreshAttributeContexts.valueComparisonCount
  }

  @concurrent
  package func resetPersistenceCacheResidencyMetricsForTesting() async {
    storeAdoptionMetrics.reset()
    await persistence.resetCacheResidencyMetricsForTesting()
  }

  @concurrent
  package func persistenceCacheResidencyMetricsForTesting() async
    -> InstantPersistenceCacheResidencyMetrics
  {
    var metrics = await persistence.cacheResidencyMetricsForTesting()
    metrics.storeSnapshotReplacementCount =
      storeAdoptionMetrics.currentStoreSnapshotReplacementCount()
    return metrics
  }

  public static func bootstrap(configuration: InstantRuntimeConfiguration) async throws -> Self {
    try await bootstrap(
      configuration: configuration,
      storageTransport: nil,
      streamFileTransport: .live
    )
  }

  public static func bootstrap(
    configuration: InstantRuntimeConfiguration,
    storageTransport: InstantStorageTransportClient?
  ) async throws -> Self {
    try await bootstrap(
      configuration: configuration,
      storageTransport: storageTransport,
      streamFileTransport: .live
    )
  }

  public static func bootstrap(
    configuration: InstantRuntimeConfiguration,
    storageTransport: InstantStorageTransportClient?,
    streamFileTransport: InstantStreamFileTransportClient
  ) async throws -> Self {
    let startupTrace = configuration.startupTrace
    let runtimeStopwatch = startupTrace.started(
      "runtime.bootstrap",
      metadata: [
        "appID": configuration.appID,
        "attributeCount": String(configuration.initialAttributes.count),
        "hasLiveTransport": String(configuration.liveTransport != nil),
      ]
    )
    let startedAt = Date()
    InstantDiagnostics.shared.record(
      .info,
      subsystem: "instant-swift-data-core",
      category: "runtime",
      event: "runtime.bootstrap-started",
      message: "Bootstrapping the Instant runtime.",
      metadata: [
        "appID": configuration.appID,
        "persistencePath": configuration.persistenceURL.path,
        "attributeCount": String(configuration.initialAttributes.count),
        "hasLiveTransport": String(configuration.liveTransport != nil),
        "autoConnect": String(configuration.autoConnectLiveTransport),
        "hasStorageTransport": String(storageTransport != nil),
      ]
    )
    do {
      let validationStopwatch = startupTrace.stopwatch()
      try validateEndpoints(configuration)
      try validateInitialAttributes(configuration.initialAttributes)
      if !configuration.initialAttributes.isEmpty {
        try configuration.deferredValueResidency.validate(
          attributes: configuration.initialAttributes
        )
        try configuration.localLookup.validate(
          attributes: configuration.initialAttributes,
          deferredValueResidency: configuration.deferredValueResidency
        )
      }
      startupTrace.completed("runtime.validation", since: validationStopwatch)

      let persistence = try SQLitePersistenceStore(
        fileURL: configuration.persistenceURL,
        startupTrace: startupTrace,
        deferredValueResidency: configuration.deferredValueResidency,
        localLookup: configuration.localLookup,
        declaredAttributes: configuration.initialAttributes,
        // #1145: a result's save names the entities it stopped owning, for the residency sweep.
        recordingOwnershipReleases: configuration.residencySweepWriteInterval < .max
      )
      let bootstrapPruningResult: InstantQueryCachePruningResult?
      let bootstrapSynchronizationBlocker: InstantSynchronizationBlocker?
      var state: InstantPersistenceState
      if configuration.localPersistenceMigrations.isEmpty {
        // The schema, the synchronization blocker, and the compact state in one persistence turn, in that order
        // (#403); they were three awaits. With application migrations, each keeps its own await and its notice below.
        let queryCachePruningPolicy = configuration.queryCachePruningPolicy
        let bootstrapNow = configuration.now()
        let preloadedLiveQueryResultCount = configuration.preloadedLiveQueryResultCount
        let retainedMutationRecovery = configuration.retainedMutationsWithoutPreparationReceipt
        configuration.actorHopRecorder?.record(.persistence)
        let opened = try await persistence.run { persistence in
          let pruningResult = try persistence.bootstrap(
            queryCachePruningPolicy: queryCachePruningPolicy,
            now: bootstrapNow,
            preloadedLiveQueryResultCount: preloadedLiveQueryResultCount
          )
          // A retained mutation with no preparation receipt is moved aside before the blocker is derived, so it no
          // longer refuses every connection while the writes behind it wait (#696).
          persistence.quarantineRetainedMutationsAtBootstrap(
            recovery: retainedMutationRecovery,
            now: bootstrapNow
          )
          let synchronizationBlocker = try persistence.synchronizationBlocker()
          return (
            pruningResult: pruningResult,
            synchronizationBlocker: synchronizationBlocker,
            state: try persistence.loadCompactState()
          )
        }
        bootstrapPruningResult = opened.pruningResult
        bootstrapSynchronizationBlocker = opened.synchronizationBlocker
        state = opened.state
      } else {
        configuration.actorHopRecorder?.record(.persistence)
        bootstrapPruningResult = try await persistence.bootstrap(
          queryCachePruningPolicy: configuration.queryCachePruningPolicy,
          now: configuration.now(),
          preloadedLiveQueryResultCount: configuration.preloadedLiveQueryResultCount
        )
        for migration in configuration.localPersistenceMigrations {
          configuration.actorHopRecorder?.record(.persistence)
          let didMigrate = try await persistence.applyLocalPersistenceMigration(migration)
          InstantDiagnostics.shared.record(
            .notice,
            subsystem: "instant-swift-data-core",
            category: "persistence",
            event: "sqlite.application-migration-completed",
            message: "Applied an application-owned local persistence migration.",
            metadata: [
              "changed": String(didMigrate),
              "name": migration.name,
            ]
          )
        }
        let retainedMutationRecovery = configuration.retainedMutationsWithoutPreparationReceipt
        let quarantineNow = configuration.now()
        configuration.actorHopRecorder?.record(.persistence)
        bootstrapSynchronizationBlocker = try await persistence.run { persistence in
          // After the application's migrations, which may rewrite the outbox, and before the blocker, in the same
          // persistence turn the blocker always took (#696).
          persistence.quarantineRetainedMutationsAtBootstrap(
            recovery: retainedMutationRecovery,
            now: quarantineNow
          )
          return try persistence.synchronizationBlocker()
        }
        configuration.actorHopRecorder?.record(.persistence)
        state = try await persistence.loadCompactState()
      }
      if let bootstrapPruningResult,
        !bootstrapPruningResult.removedCacheKeys.isEmpty
      {
        InstantDiagnostics.shared.record(
          .debug,
          subsystem: "instant-swift-data-core",
          category: "query",
          event: "query-cache.pruned-at-bootstrap",
          message: "Pruned unloaded persisted query results during runtime bootstrap.",
          metadata: [
            "remainingCount": String(bootstrapPruningResult.remainingEntryCount),
            "removedCount": String(bootstrapPruningResult.removedCacheKeys.count),
          ]
        )
      }
      let storeMaterializationStopwatch = startupTrace.stopwatch()
      let store = InstantStore(
        snapshot: state.snapshot.store,
        deferredValueResidency: configuration.deferredValueResidency
      )
      let outbox = InstantOutbox(mutations: state.snapshot.outbox)
      startupTrace.completed(
        "runtime.store-materialization",
        since: storeMaterializationStopwatch,
        metadata: [
          "attributeCount": String(state.snapshot.store.attributes.count),
          "tripleCount": String(state.snapshot.store.triples.count),
          "outboxCount": String(state.snapshot.outbox.count),
        ]
      )

      let attributeMergeStopwatch = startupTrace.stopwatch()
      var didChangeAttributes = false
      if !configuration.initialAttributes.isEmpty {
        var didBootstrapAttributes = false
        for attempt in 1...5 {
          configuration.actorHopRecorder?.record(.store)
          // Capture the durable diff base before mutating the hot store. On a
          // fresh database both the durable and hot triple arrays are empty;
          // taking this snapshot after the merge makes the new attributes look
          // unchanged and leaves SQLite without schema/cardinality metadata.
          let previousForDiff = state.snapshot.store
          let storeMergeStopwatch = startupTrace.stopwatch()
          let storeSnapshot = await store.mergeAttributesIfChanged(configuration.initialAttributes)
          startupTrace.completed(
            "runtime.attribute-store-merge",
            since: storeMergeStopwatch,
            metadata: [
              "attempt": String(attempt),
              "changed": String(storeSnapshot != nil),
            ]
          )
          guard let storeSnapshot else {
            didBootstrapAttributes = true
            break
          }
          configuration.actorHopRecorder?.record(.persistence)
          let didSave = try await persistence.saveRuntimePreparedStoreSnapshot(
            storeSnapshot,
            replacing: previousForDiff,
            expectedStoreRevision: state.storeRevision,
            expectedOutboxRevision: state.outboxRevision,
            expectedAttributeRevision: state.attributeRevision
          )
          if didSave {
            didChangeAttributes = true
            let triplesChanged = storeSnapshot.triples != previousForDiff.triples
            let attributesChanged = storeSnapshot.attributes != previousForDiff.attributes
            state = InstantPersistenceState(
              snapshot: InstantPersistenceSnapshot(
                store: storeSnapshot,
                outbox: state.snapshot.outbox
              ),
              storeRevision: state.storeRevision + (triplesChanged ? 1 : 0),
              outboxRevision: state.outboxRevision,
              attributeRevision: state.attributeRevision + (attributesChanged ? 1 : 0),
              queryResultRevision: state.queryResultRevision
            )
            didBootstrapAttributes = true
            break
          }
          configuration.actorHopRecorder?.record(.persistence)
          let reloaded = try await persistence.loadStateWithSource()
          state = reloaded.state
          switch reloaded.storeAdoption {
          case .none:
            break
          case let .attributes(attributes):
            configuration.actorHopRecorder?.record(.store)
            _ = await store.replaceAttributes(attributes)
          case let .snapshot(snapshot):
            configuration.actorHopRecorder?.record(.store)
            await store.replaceSnapshot(snapshot)
          }
          configuration.actorHopRecorder?.record(.outbox)
          await outbox.replace(with: state.snapshot.outbox)
        }
        guard didBootstrapAttributes else {
          throw InstantError(
            code: .persistenceFailed,
            operation: "bootstrap attributes",
            message: "The local Instant cache changed repeatedly while bootstrapping schema attributes.",
            recovery: "Retry launch after other writers finish updating the shared cache."
          )
        }
      } else {
        startupTrace.completed(
          "runtime.attribute-store-merge",
          durationMilliseconds: 0,
          metadata: ["skipped": "true"]
        )
      }
      startupTrace.completed(
        "runtime.attribute-merge",
        since: attributeMergeStopwatch,
        metadata: [
          "changed": String(didChangeAttributes),
          "requestedAttributeCount": String(configuration.initialAttributes.count),
          "storedAttributeCount": String(state.snapshot.store.attributes.count),
        ]
      )

      let runtime = Self(
        configuration: configuration,
        store: store,
        outbox: outbox,
        persistence: persistence,
        storageTransport: storageTransport,
        streamFileTransport: streamFileTransport,
        storeRevision: state.storeRevision,
        attributeRevision: state.attributeRevision
      )

      var bootstrapPrunedTripleCount = 0
      if let bootstrapSynchronizationBlocker {
        configuration.actorHopRecorder?.record(.deliveryPump)
        await runtime.mutationDeliveryPump.suspend()
        InstantDiagnostics.shared.record(
          .notice,
          subsystem: "instant-swift-data-core",
          category: "query",
          event: "live-query-results.bootstrap-prune-blocked",
          message:
            "Preserved persisted live-query materialization because local synchronization requires manual recovery.",
          metadata: [
            "blockedMutationCount": String(
              bootstrapSynchronizationBlocker.blockedMutationCount
            ),
            "firstMutationID": bootstrapSynchronizationBlocker.firstMutationID,
          ]
        )
      } else {
        do {
          // One unbounded batch, as before: nothing else runs yet. It reads the hot store's facts of only the entities
          // the removed results held and retracts what it drops in place (#654), where it used to diff the whole
          // store into SQLite and index the store again from the result. The compact state's outbox it then replaced
          // the outbox with is always empty, as the outbox was made from.
          let pruning = try await runtime.pruneLiveQueryResultsBatch(
            policy: configuration.liveQueryResultPruningPolicy,
            now: configuration.now(),
            preservingQueryKeys: [],
            maximumRemovedTripleCount: nil,
            carriedReleasedIdentities: []
          )
          if !pruning.result.removedQueryKeys.isEmpty {
            bootstrapPrunedTripleCount = pruning.result.removedOrphanedTripleCount
            InstantDiagnostics.shared.record(
              .debug,
              subsystem: "instant-swift-data-core",
              category: "query",
              event: "live-query-results.pruned-at-bootstrap",
              message: "Pruned unloaded persisted live query results during runtime bootstrap.",
              metadata: [
                "remainingCount": String(pruning.result.remainingEntryCount),
                "remainingTripleCount": String(pruning.result.remainingTripleCount),
                "removedCount": String(pruning.result.removedQueryKeys.count),
                "removedOrphanedTripleCount": String(
                  pruning.result.removedOrphanedTripleCount
                ),
              ]
            )
          }
        } catch {
          InstantDiagnostics.shared.record(
            error: error,
            subsystem: "instant-swift-data-core",
            category: "query",
            event: "live-query-results.bootstrap-prune-failed",
            message: "Could not prune persisted live query results during runtime bootstrap."
          )
        }
      }

      // #1132: the first status and session, so the reads and observations that follow answer without the gate.
      await runtime.seedStatusAndSessionReads()
      runtime.startUserCookieSyncOnStartup()
      if bootstrapSynchronizationBlocker == nil {
        runtime.startAutomaticLiveConnectionIfNeeded()
      }
      startupTrace.completed(
        "runtime.services-scheduled",
        durationMilliseconds: 0,
        metadata: [
          "autoConnect": String(configuration.autoConnectLiveTransport),
          "cookieSyncScheduled": "true",
        ]
      )
      InstantDiagnostics.shared.record(
        .notice,
        subsystem: "instant-swift-data-core",
        category: "runtime",
        event: "runtime.bootstrap-completed",
        message: "Instant runtime bootstrap completed.",
        metadata: [
          "appID": configuration.appID,
          "durationMilliseconds": String(
            Int64((Date().timeIntervalSince(startedAt) * 1_000).rounded())
          ),
          "storedAttributeCount": String(state.snapshot.store.attributes.count),
          "storedTripleCount": String(state.snapshot.store.triples.count - bootstrapPrunedTripleCount),
          "outboxCount": String(state.snapshot.outbox.count),
        ]
      )
      startupTrace.completed(
        "runtime.bootstrap",
        since: runtimeStopwatch,
        metadata: [
          "storedAttributeCount": String(state.snapshot.store.attributes.count),
          "storedTripleCount": String(state.snapshot.store.triples.count - bootstrapPrunedTripleCount),
          "outboxCount": String(state.snapshot.outbox.count),
        ]
      )
      return runtime
    } catch {
      startupTrace.failed("runtime.bootstrap", error: error, since: runtimeStopwatch)
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "runtime",
        event: "runtime.bootstrap-failed",
        message: "Instant runtime bootstrap failed.",
        metadata: [
          "appID": configuration.appID,
          "persistencePath": configuration.persistenceURL.path,
          "durationMilliseconds": String(
            Int64((Date().timeIntervalSince(startedAt) * 1_000).rounded())
          ),
        ]
      )
      throw error
    }
  }

  private static func validateInitialAttributes(_ attributes: [InstantAttribute]) throws {
    if let attribute = attributes.first(where: {
      $0.name == InstantQueryOrder.serverCreatedAtField
    }) {
      throw InstantError(
        code: .validationFailed,
        operation: "bootstrap attributes",
        namespace: attribute.namespace,
        path: attribute.name,
        localID: attribute.id,
        message: "'\(InstantQueryOrder.serverCreatedAtField)' is reserved for order-only metadata.",
        recovery:
          "Rename the schema field, and use InstantQueryOrder.serverCreatedAt when ordering by "
          + "server creation time."
      )
    }
  }

  private static func validateEndpoints(_ configuration: InstantRuntimeConfiguration) throws {
    guard InstantRuntimeConfiguration.isValidAPIURI(configuration.apiURI) else {
      throw Self.endpointValidationFailed(
        name: "apiURI",
        requirement: "an absolute http or https URL with a host and no query or fragment"
      )
    }
    guard InstantRuntimeConfiguration.isValidWebSocketURI(configuration.websocketURI) else {
      throw endpointValidationFailed(
        name: "websocketURI",
        requirement: "an absolute ws or wss URL with a host and no query or fragment"
      )
    }
    if let firstPartyURL = configuration.firstPartyURL {
      guard InstantRuntimeConfiguration.isValidAPIURI(firstPartyURL) else {
        throw endpointValidationFailed(
          name: "firstPartyURL",
          requirement: "an absolute http or https URL with a host and no query or fragment"
        )
      }
    }
  }

  private static func endpointValidationFailed(name: String, requirement: String) -> InstantError {
    InstantError(
      code: .validationFailed,
      operation: "bootstrap endpoint configuration",
      path: name,
      message: "\(name) must be \(requirement).",
      recovery: "Check the Instant runtime endpoint configuration before bootstrapping."
    )
  }

  private static func cookieSyncISOString(from timestamp: InstantTimestamp) -> String {
    let date = Date(timeIntervalSince1970: Double(timestamp.milliseconds) / 1000)
    return cookieSyncDateFormatter().string(from: date)
  }

  private static func cookieSyncMilliseconds(from value: String) -> Int64? {
    for formatter in cookieSyncDateFormatters() {
      guard let date = formatter.date(from: value) else { continue }
      return Int64((date.timeIntervalSince1970 * 1000).rounded())
    }
    return nil
  }

  private static func cookieSyncDateFormatter() -> ISO8601DateFormatter {
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    return formatter
  }

  private static func cookieSyncDateFormatters() -> [ISO8601DateFormatter] {
    let internetDateTimeFormatter = ISO8601DateFormatter()
    internetDateTimeFormatter.formatOptions = [.withInternetDateTime]
    return [cookieSyncDateFormatter(), internetDateTimeFormatter]
  }

  @discardableResult
  @concurrent
  public func transact(
    operations: [InstantTripleOperation],
    source: String = "local"
  ) async throws -> InstantStoreMutationResult {
    let transactionID = configuration.makeID()
    // #1648: no `createdAt`, so the write takes its place in the outbox inside the gate. Passing `now()` from here
    // skipped the step past the tail, and two writes in one millisecond went out in id order.
    return try await transact(
      InstantStoreTransaction(id: transactionID, operations: operations),
      source: source
    )
  }

  /// Commits a local write: it is applied to the local store and saved to the durable outbox, and delivery sends it in
  /// the order writes were made. Returns once both are durable, never after the server; offline it still succeeds.
  ///
  /// - Parameter createdAt: When `nil` (the default), the write's outbox time is assigned when it enters the operation
  ///   gate, after every earlier write: `max(now, tail + 1)`. A non-nil time is kept exactly; a write that ties with
  ///   another goes out in transaction-id order.
  @discardableResult
  @concurrent
  public func transact(
    _ transaction: InstantStoreTransaction,
    createdAt: InstantTimestamp? = nil,
    source: String = "local"
  ) async throws -> InstantStoreMutationResult {
    try await transact(
      transaction,
      creation: createdAt.map { .explicit($0) } ?? .afterOutboxTail,
      source: source
    )
  }

  /// ``transact(_:createdAt:source:)`` with the write's creation time chosen by `creation` (#1648).
  @discardableResult
  @concurrent
  package func transact(
    _ transaction: InstantStoreTransaction,
    creation: InstantLocalWriteCreation,
    source: String = "local"
  ) async throws -> InstantStoreMutationResult {
    let startedAt = Date()
    InstantDiagnostics.shared.record(
      .debug,
      subsystem: "instant-swift-data-core",
      category: "mutation",
      event: "transaction.started",
      message: "Started an Instant transaction.",
      metadata: [
        "appID": configuration.appID,
        "operationCount": String(transaction.operations.count),
        "source": source,
      ],
      correlationID: transaction.id
    )
    var enteredOperationGate = false
    do {
      // A cancelled caller must not keep a queue slot and then run the write
      // anyway. Cancellation is honored only before acquisition, so a
      // transaction that has already started still commits atomically.
      // #1648: every local write holds the gate under the public entry's name, whichever entry it came through: the
      // gate's timeline, stall reports and the concurrency baselines name the holder by it.
      try await enterOperationGateUnlessCancelled(
        operation: "transact(_:createdAt:source:)",
        priority: .interactive
      )
      enteredOperationGate = true
      let committed = try await performTransact(transaction, creation: creation, source: source)
      await leaveOperationGate()
      enteredOperationGate = false
      connectionHealthRecorder.recordLocalCommit(at: configuration.now().date)
      // Local-first (Instant JS pushOps): return after durable optimistic commit.
      // Do not await websocket delivery here — that couples every increment/send to
      // RTT and makes onOptimisticCommit fire only after the wire send. Admit the
      // work to the one owned delivery pump (the same helper used while connecting).
      // #653: a write its save claimed needs no pass; the pump sends its queued window.
      await startLiveMutationDeliveryIfNeeded(pass: !committed.claimedAtSave)
      // Observers refresh after the gate's release (#473), as Reactor.js `pushOps` returns before the `notifyOne`
      // calls its `notifyAll` schedules run. Writes committed before this publication are published with it.
      var result = committed.result
      if let publication = committed.publication {
        recordActorHop(.store)
        result.emissions = await store.publishCommittedChanges(publication)
      }
      InstantDiagnostics.shared.record(
        .debug,
        subsystem: "instant-swift-data-core",
        category: "mutation",
        event: "transaction.optimistic-commit",
        message: "Transaction committed to the local cache and entered sync processing.",
        metadata: [
          "appID": configuration.appID,
          "changedEntityCount": String(result.changedEntityIDs.count),
          "emissionCount": String(result.emissions.count),
          "tripleCount": String(result.tripleCount),
          "durationMilliseconds": String(
            Int64((Date().timeIntervalSince(startedAt) * 1_000).rounded())
          ),
        ],
        correlationID: transaction.id
      )
      return result
    } catch {
      if enteredOperationGate {
        await leaveOperationGate()
      }
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "mutation",
        event: "transaction.failed",
        message: "Instant transaction failed.",
        metadata: [
          "appID": configuration.appID,
          "operationCount": String(transaction.operations.count),
          "source": source,
          "durationMilliseconds": String(
            Int64((Date().timeIntervalSince(startedAt) * 1_000).rounded())
          ),
        ],
        correlationID: transaction.id
      )
      throw error
    }
  }

  private func performTransact(
    _ transaction: InstantStoreTransaction,
    creation: InstantLocalWriteCreation,
    source: String
  ) async throws -> InstantLocalWriteCommit {
    var mutation: PendingMutation?

    for _ in 0..<5 {
      // Each phase is named, so a stall or a slow handoff says which one held the operation gate (#473).
      operationGate.markHolderPhase("read state")
      // #1006: nothing reaches the store's tables before the save below, so a hydration that read without the gate
      // need not wait for this write until then.
      operationGate.markHolderWrites([])
      // Every SQLite read this attempt makes before it prepares the write, in one persistence turn (#403).
      let reads = try await loadLocalWriteReads(transaction, draft: mutation)
      let state = reads.load.state
      operationGate.markHolderPhase("adopt store")
      await adoptPersistedStoreIfNeeded(reads.load.storeAdoption)
      installedStoreRevisions.install(
        storeRevision: state.storeRevision,
        attributeRevision: state.attributeRevision
      )
      guard let checks = reads.checks else {
        recordActorHop(.store)
        return InstantLocalWriteCommit(
          result: InstantStoreMutationResult(
            transactionID: transaction.id,
            changedEntityIDs: [],
            tripleCount: await store.currentTripleCount(),
            emissions: []
          ),
          publication: nil
        )
      }
      // Resolving shared-root targets needs a full store snapshot, which materializes and sorts
      // every fact. Without an active share no target can be refused, so skip both.
      if checks.hasActiveShares {
        let storeSnapshotForAuth = await authoritativeStoreSnapshot(from: state)
        try await authorizeSharedRootWrites(
          transaction: transaction,
          snapshot: storeSnapshotForAuth
        )
      }
      guard let hydrated = checks.sameIDMutations else { continue }
      if let existingMutation = hydrated.first {
        guard existingMutation.status == .pending else {
          throw validationFailed(
            operation: "transact",
            localID: transaction.id,
            message:
              "Mutation '\(transaction.id)' already exists in the local outbox with status '\(existingMutation.status.rawValue)'.",
            recovery:
              "Use a new transaction id, or retry the existing outbox mutation before sending it again."
          )
        }
        guard Self.hasSameWireIntent(existingMutation, transaction) else {
          throw validationFailed(
            operation: "transact",
            localID: transaction.id,
            message:
              "Mutation '\(transaction.id)' is already pending with different operations.",
            recovery:
              "Reuse the same prepared transaction when retrying, or generate a new transaction id."
          )
        }
        recordActorHop(.persistence)
        let receiptValidation = try await persistence.validatePreparedOptimisticEffectReceipts(
          [existingMutation],
          expectedOutboxRevision: state.outboxRevision
        )
        guard receiptValidation.matchesOutboxRevision else { continue }
        if let untrustedMutationID = receiptValidation.firstUntrustedMutationID {
          throw unknownOptimisticOverlayState(
            id: untrustedMutationID,
            operation: "transact"
          )
        }
        recordActorHop(.outbox)
        await outbox.replace(existingMutation)
        recordActorHop(.store)
        return InstantLocalWriteCommit(
          result: InstantStoreMutationResult(
            transactionID: transaction.id,
            changedEntityIDs: [],
            tripleCount: await store.currentTripleCount(),
            emissions: []
          ),
          publication: nil
        )
      }
      guard let aliasReplay = checks.aliasReplay, aliasReplay.matchesRevisions else { continue }
      if let alias = aliasReplay.alias {
        throw validationFailed(
          operation: "transact",
          localID: transaction.id,
          message:
            "Mutation '\(transaction.id)' is permanently reserved by an outbox supersession lifecycle whose \(alias.isPending ? "pending" : "completed") survivor is '\(alias.currentMutationID)'.",
          recovery:
            "Observe the existing transaction lifecycle, or use a new transaction id for a new write."
        )
      }
      guard let creationCursor = checks.creationCursor, creationCursor.matchesRevision else { continue }
      // #1648: the write's place in the outbox is decided here, under the gate, after the tail: the order writes enter
      // the gate is the order delivery sends them, as Reactor.js `pushOps` numbers each mutation `max(order) + 1`.
      var pendingMutation: PendingMutation
      if var existingDraft = mutation {
        if creation.explicitTime == nil {
          existingDraft.createdAt = Self.monotonicOutboxTimestamp(
            existingDraft.createdAt,
            after: creationCursor.timestamp
          )
          mutation = existingDraft
        }
        pendingMutation = existingDraft
      } else {
        let newMutation = PendingMutation(
          id: transaction.id,
          createdAt: creation.explicitTime
            ?? Self.monotonicOutboxTimestamp(
              configuration.now(),
              after: creationCursor.timestamp
            ),
          transaction: transaction
        )
        mutation = newMutation
        pendingMutation = newMutation
      }
      if creation == .afterOutboxTailStampingFacts {
        // Each attempt restamps the caller's facts at this attempt's time, so a retry that steps the time keeps them
        // equal; #296's restamp below runs again on the result.
        let createdAt = pendingMutation.createdAt
        pendingMutation.transaction.operations = transaction.operations.map { $0.rebased(at: createdAt) }
        mutation = pendingMutation
      }
      let immediateTail: InstantOutboxImmediateTailLoad
      if let tailRead = checks.immediateTail {
        if let invalidTail = tailRead.invalidTail {
          // The read found an undecodable or oversized tail. The repair always reports moved revisions, so reload.
          recordActorHop(.persistence)
          _ = try await persistence.quarantineInvalidImmediateSupersessionTail(
            invalidTail,
            expectedStoreRevision: state.storeRevision,
            expectedOutboxRevision: state.outboxRevision
          )
          continue
        }
        immediateTail = tailRead.load
        guard immediateTail.matchesRevisions else { continue }
      } else {
        // The final save still compares both revisions atomically. Skipping
        // this read is safe and keeps partial/reference writes off the tail
        // body path entirely.
        immediateTail = InstantOutboxImmediateTailLoad(
          matchesRevisions: true,
          mutation: nil
        )
      }
      recordActorHop(.store)
      // The attempt's state load adopts every SQLite-source snapshot, including an authoritative
      // empty one. The hot indexes are therefore the single preparation source for both cache hits
      // and cross-runtime revision changes.
      let supersededTail: PendingMutation? = immediateTail.mutation.flatMap { predecessor in
        guard predecessor.rollbackTransaction != nil,
          OutboxSameEntitySupersession.canReplaceImmediateTail(
            predecessor,
            with: pendingMutation,
            attributes: state.snapshot.store.attributes
          )
        else { return nil }
        return predecessor
      }
      operationGate.markHolderPhase("load facts beside memory")
      let besideMemory = try await factsBesideMemoryForPreparing(transaction)
      operationGate.markHolderPhase("prepare")
      func prepareLocalWrite(_ transaction: InstantStoreTransaction) async throws -> PreparedStoreMutation {
        if let supersededTail, let rollback = supersededTail.rollbackTransaction {
          // The current store includes the predecessor overlay. Peel exactly that
          // layer and apply the newcomer on the pre-predecessor baseline. The
          // generated newcomer rollback therefore restores authoritative state
          // directly, regardless of how many earlier ids alias this survivor.
          return try await store.prepare(
            peelingOverlays: [rollback],
            thenApplying: transaction,
            hydratingDeferredValues: besideMemory.deferredValues,
            loadingFactsKeptOnDisk: besideMemory.keptOnDisk
          )
        }
        return try await store.prepareCurrent(
          transaction,
          hydratingDeferredValues: besideMemory.deferredValues,
          loadingFactsKeptOnDisk: besideMemory.keptOnDisk
        )
      }
      var prepared = try await prepareLocalWrite(pendingMutation.transaction)
      // A pending write shows on top of everything the server sent (upstream `_applyOptimisticUpdates`), but
      // cardinality-one facts resolve by stamp, and a resident fact can carry a later stamp than this write: a server
      // fact from a clock ahead of this device's, or an overlay a server rebase restamped. The write then lost and
      // stayed invisible, and delivery dropped it as older than the visible state, until the next whole-component
      // rebase restamped it (#296). A write appended at the outbox tail is newest in domain order, so stamp the facts
      // that lost past the store's newest fact, as that replay would. A write created before a queued one keeps domain
      // order and may lose. Only local stamps change; `add-triple` carries no time.
      // Ties on `createdAt` are ordered by id, as delivery orders them.
      let isOutboxTail = creationCursor.tail.map { tail in
        (pendingMutation.createdAt.milliseconds, pendingMutation.id) > (tail.createdAtMilliseconds, tail.mutationID)
      } ?? true
      if isOutboxTail, let winning = Self.localWriteStampedToWin(
        pendingMutation.transaction,
        prepared: prepared,
        deferredAttributeIDs: configuration.deferredValueResidency.attributeIDs
      ) {
        pendingMutation.transaction = winning
        mutation = pendingMutation
        recordActorHop(.store)
        prepared = try await prepareLocalWrite(winning)
      }
      Self.installPreparedOptimisticEffect(
        in: &pendingMutation,
        rollback: Self.rollbackTransaction(
          mutationID: pendingMutation.id,
          prepared: prepared
        )
      )
      mutation = pendingMutation
      try InstantAutomaticOutboxAdmission.validateNewMutation(pendingMutation)
      if let supersededTail {
        await configuration.onLocalMutationSupersessionPreparedForTesting?(
          supersededTail.id,
          pendingMutation.id
        )
      }
      // #1006: the save writes these entities' facts; a hydration that read one of them waits for the store commit.
      operationGate.markHolderWrites(prepared.result.changedEntityIDs.union(prepared.deferredValueChangedEntityIDs))
      // #653: a write delivery could send at once is claimed by its own save, as Reactor.js `pushOps` sends a mutation
      // as it records it; the claim turn read it back and fingerprinted it again (3.06 ms a claim on the phone).
      // A write with an explicit time is claimed too when it is the tail: the store checks that, and that nothing is ready
      // ahead of it, inside the save.
      let claimAtSave = supersededTail == nil ? await claimAtSaveRequest() : nil
      operationGate.markHolderPhase("save")
      let saved = try await saveLocalMutationReadingConnectionStatus(
        prepared: prepared,
        pendingMutation: pendingMutation,
        supersededTail: supersededTail,
        state: state,
        claimingForDelivery: claimAtSave?.claim
      )
      if saved.didSave {
        InstantEnergyMeter.record(.transaction)
        InstantEnergyMeter.record(supersededTail == nil ? .outboxRowWritten : .outboxRowSuperseded)
        await configuration.onLocalMutationPersistedBeforeStorePublicationForTesting?(
          transaction.id
        )
        // The store commits under the gate; its observers refresh after the gate's release (#473).
        operationGate.markHolderPhase("commit store")
        recordActorHop(.store)
        let committed = await store.commitDeferringPublication(prepared)
        operationGate.markHolderWrites([])
        installedStoreRevisions.install(
          storeRevision: state.storeRevision + 1,
          attributeRevision: state.attributeRevision
        )
        if let connectionStatus = saved.connectionStatus {
          operationGate.markHolderPhase("publish status")
          await publishConnectionStatus(from: connectionStatus)
        } else {
          // #1132: the write changed what the status reads; the next status read reads it again.
          latestConnectionStatusInputs.withLock { $0 = nil }
        }
        var claimedAtSave = false
        if let claim = saved.claim {
          // #653: queued under the gate, so windows reach the pump in the order their writes were saved.
          operationGate.markHolderPhase("queue claimed write")
          recordActorHop(.outbox)
          for mutation in claim.mutations {
            await outbox.replace(mutation)
          }
          recordActorHop(.deliveryPump)
          claimedAtSave = await mutationDeliveryPump.enqueueClaimedAtSave(
            InstantAutomaticOutboxTransportSelection(
              mutations: InstantBoundedOutboxDelivery.transportMutations(in: claim),
              claimToken: claim.claimToken,
              claimedMutationIDs: Set(claim.mutations.map(\.id)),
              reclaimedMutationIDs: [],
              nextClaimDeadlineMilliseconds: claim.nextClaimDeadlineMilliseconds,
              shouldContinueImmediately: false,
              claimedInSessionGeneration: claimAtSave?.sessionGeneration
            )
          )
        }
        // #1145: the entities this write changed may leave memory once the server proved it and no stored result owns
        // them.
        if residencySweep.recordWrite(
          changing: committed.prepared.result.changedEntityIDs,
          interval: configuration.residencySweepWriteInterval
        ) {
          requestResidencySweep()
        }
        return InstantLocalWriteCommit(
          result: committed.prepared.result,
          publication: committed.publication,
          claimedAtSave: claimedAtSave
        )
      }
    }

    throw transactionChangedDuringPersistence(id: transaction.id)
  }

  /// One transact attempt's SQLite reads before it prepares the write, in one persistence turn (#403).
  ///
  /// These were six awaits: the state and its revisions, active shares, the same-id replay check, the alias check, the
  /// creation cursor, and the supersession tail. They run in that order, each with its own SQLite transaction and
  /// revision check, and stop where the attempt stops: after the state when there is nothing to write, and after a
  /// moved revision, a same-id row, or an alias. Nothing else runs on the store between them. Reactor.js reads the same
  /// facts from memory in one synchronous pass (`pushOps`, Reactor.js:1509).
  private func loadLocalWriteReads(
    _ transaction: InstantStoreTransaction,
    draft: PendingMutation?
  ) async throws -> InstantLocalWriteReads {
    let installedRevisions = installedStoreRevisions.snapshot()
    let appID = configuration.appID
    let serverApplyGate = serverApplyGate
    let newcomerTransaction = draft?.transaction ?? transaction
    let newcomerIsPending = (draft?.status ?? .pending) == .pending
    return try await withPersistence { persistence in
      let load = try persistence.loadStateWithSource(
        installedStoreRevision: installedRevisions.store,
        installedAttributeRevision: installedRevisions.attributes
      )
      let state = load.state
      guard !transaction.operations.isEmpty else {
        return InstantLocalWriteReads(load: load, checks: nil)
      }
      var checks = InstantLocalWriteReads.Checks(
        hasActiveShares: try persistence.hasActiveShares(appID: appID)
      )
      checks.sameIDMutations = try persistence.loadOutboxMutations(
        statuses: [.pending, .confirmed, .failed],
        ids: [transaction.id],
        limit: 1,
        expectedStoreRevision: state.storeRevision,
        expectedOutboxRevision: state.outboxRevision
      )
      guard checks.sameIDMutations?.isEmpty == true else {
        return InstantLocalWriteReads(load: load, checks: checks)
      }
      let aliasReplay = try persistence.loadOutboxAliasReplay(
        id: transaction.id,
        expectedStoreRevision: state.storeRevision,
        expectedOutboxRevision: state.outboxRevision
      )
      checks.aliasReplay = aliasReplay
      guard aliasReplay.matchesRevisions, aliasReplay.alias == nil else {
        return InstantLocalWriteReads(load: load, checks: checks)
      }
      let creationCursor = try persistence.latestOutboxCreationTimestamp(
        expectedOutboxRevision: state.outboxRevision
      )
      checks.creationCursor = creationCursor
      guard creationCursor.matchesRevision else {
        return InstantLocalWriteReads(load: load, checks: checks)
      }
      // A server refresh may be preparing from the exact current tail outside
      // the operation gate. Keep each new mutation append-only until that
      // refresh has either caught it up or committed; replacing the old tail
      // would erase the durable delta needed to preserve both overlays.
      if !serverApplyGate.isHeldSnapshot,
        newcomerIsPending,
        OutboxSameEntitySupersession.isEligibleImmediateTailNewcomer(
          newcomerTransaction,
          attributes: state.snapshot.store.attributes
        )
      {
        checks.immediateTail = try persistence.readImmediateSupersessionTail(
          expectedStoreRevision: state.storeRevision,
          expectedOutboxRevision: state.outboxRevision
        )
      }
      return InstantLocalWriteReads(load: load, checks: checks)
    }
  }

  /// Saves one prepared local write, then reads the connection status it changed, in one persistence turn (#403).
  ///
  /// The save is the durability point of `transact`; its SQLite transaction commits before the status read starts.
  /// A failed status read publishes nothing and never undoes the write, as the `try?` around the separate status
  /// publish did.
  private func saveLocalMutationReadingConnectionStatus(
    prepared: PreparedStoreMutation,
    pendingMutation: PendingMutation,
    supersededTail: PendingMutation?,
    state: InstantPersistenceState,
    claimingForDelivery claimRequest: InstantAutomaticOutboxClaimRequest? = nil
  ) async throws -> InstantLocalWriteSave {
    let changedEntityTriples = prepared.changedEntityTriples
    let changedFactScope = prepared.factScope
    let storeRevision = state.storeRevision
    let attributeRevision = state.attributeRevision
    let outboxRevision = state.outboxRevision
    let keys = connectionStatusKeys
    return try await withPersistence { persistence in
      let saved = try persistence.saveLocalMutation(
        changedEntityTriples: changedEntityTriples,
        changedFactScope: changedFactScope,
        pendingMutation: pendingMutation,
        supersedingImmediateTail: supersededTail,
        // The admission's byte bound, on the body the save encodes for the row (#1491).
        admittingNewWrite: true,
        expectedStoreRevision: storeRevision,
        expectedAttributeRevision: attributeRevision,
        expectedOutboxRevision: outboxRevision,
        claimingForDelivery: claimRequest
      )
      guard saved.didSave else {
        return InstantLocalWriteSave(didSave: false, connectionStatus: nil)
      }
      return InstantLocalWriteSave(
        didSave: true,
        connectionStatus: try? Self.connectionStatusInputs(
          in: persistence,
          keys: keys,
          knownPendingMutationCount: nil
        ),
        claim: saved.claim
      )
    }
  }

  private func factsBesideMemoryForPreparing(
    _ transaction: InstantStoreTransaction
  ) async throws -> InstantFactsBesideMemory {
    try await factsBesideMemoryForPreparing([transaction])
  }

  /// What a write reads from SQLite before it prepares, in one persistence turn: the deferred values of the entities it
  /// can touch, and every fact this device keeps of each entity it names that memory holds no fact of (#1165).
  ///
  /// Upstream keeps one store per query result, so a write never meets an entity its store holds in part. This runtime
  /// keeps one store for every result over SQLite, and after a relaunch memory holds only what the stored results own
  /// (#1006): a write prepared against memory alone handled an entity kept on disk as a new one, so its save deleted the
  /// facts the write did not restate, and a strict update of it threw. The residency sweep (#1145) and closed results
  /// kept on disk (#1500) make such entities routine.
  private func factsBesideMemoryForPreparing(
    _ transactions: [InstantStoreTransaction]
  ) async throws -> InstantFactsBesideMemory {
    guard !transactions.isEmpty else { return InstantFactsBesideMemory() }
    // Upstream applies deep merges and optimistic rebases against one complete store. Load only
    // the entities these transactions can touch into the throwaway prepared indexes; commit strips
    // the configured payload attributes before installing the next hot store.
    let policy = configuration.deferredValueResidency
    var namedEntityIDs: Set<String> = []
    for transaction in transactions {
      namedEntityIDs.formUnion(policy.directEntityIDs(in: transaction))
    }
    recordActorHop(.store)
    // One turn finds both. An entity addressed by a lookup resolves against memory, as before: Scribe writes none, and a
    // lookup on disk needs its attribute's index.
    let names = try await store.entityIDsForPreparing(
      named: namedEntityIDs,
      resolving: policy.isEnabled ? transactions : []
    )
    let keptOnDiskEntityIDs = names.withoutFacts
    var deferredEntityIDs: Set<String> = []
    if policy.isEnabled {
      deferredEntityIDs = namedEntityIDs.union(names.resolved)
      for transaction in transactions where policy.requiresEntityDiscovery(in: transaction) {
        if await mayChangeDeferredValuesItDoesNotName(transaction, policy: policy),
          let preview = try? await store.prepareCurrent(transaction)
        {
          deferredEntityIDs.formUnion(preview.result.changedEntityIDs)
        }
      }
    }
    guard !deferredEntityIDs.isEmpty || !keptOnDiskEntityIDs.isEmpty else { return InstantFactsBesideMemory() }
    recordActorHop(.persistence)
    return try await persistence.loadFactsBesideMemory(
      deferredAttributeIDs: policy.attributeIDs,
      deferredEntityIDs: deferredEntityIDs,
      keptOnDiskEntityIDs: keptOnDiskEntityIDs
    )
  }

  /// Whether preparing `transaction` can change the deferred values of entities it does not name, so a throwaway prepare
  /// must find them before the real one (#1153). Only a delete or a lookup can. A delete in a namespace whose delete
  /// reaches no namespace holding a configured attribute cannot: Scribe's finished line deletes its `liveLines` row,
  /// which links to nothing, and its preview found nothing to load while copying everything the real prepare copies.
  private func mayChangeDeferredValuesItDoesNotName(
    _ transaction: InstantStoreTransaction,
    policy: InstantDeferredValueResidencyPolicy
  ) async -> Bool {
    let attributes = await store.preparationBase().attributes
    var deferredNamespaces: Set<String> = []
    for attributeID in policy.attributeIDs {
      // A configured attribute the schema does not know could be anywhere.
      guard let attribute = attributes.exactAttribute(id: attributeID) ?? attributes[attributeID] else { return true }
      deferredNamespaces.insert(attribute.namespace)
    }
    for operation in transaction.operations {
      switch operation {
      case let .deleteEntityInNamespace(_, namespace):
        if attributes.deleteCanReach(deferredNamespaces, from: namespace) { return true }
      case .deleteEntity, .deleteEntityByLookup, .requireEntityMissingByLookup, .requireEntityExistsByLookup,
        .mergeByLookup, .insertByLookup, .retractByLookup, .ruleParamsByLookup:
        return true
      case .requireEntityMissing, .requireEntityExists, .requireTripleExists, .merge, .insert, .retract, .ruleParams:
        continue
      }
    }
    return false
  }

  private static func monotonicOutboxTimestamp(
    _ requested: InstantTimestamp,
    after mutations: [PendingMutation]
  ) -> InstantTimestamp {
    guard
      let latest = mutations.map(\.createdAt).max(),
      requested <= latest,
      latest.milliseconds < Int64.max
    else { return requested }
    return InstantTimestamp(milliseconds: latest.milliseconds + 1)
  }

  private static func monotonicOutboxTimestamp(
    _ requested: InstantTimestamp,
    after latest: InstantTimestamp?
  ) -> InstantTimestamp {
    guard let latest, requested <= latest, latest.milliseconds < Int64.max else {
      return requested
    }
    return InstantTimestamp(milliseconds: latest.milliseconds + 1)
  }

  /// A replayed pending mutation may have newer internal write timestamps than the caller's
  /// original transaction. Those timestamps keep the durable body aligned with its optimistic
  /// overlay, but they are not part of the transaction's server-visible intent.
  private static func hasSameWireIntent(
    _ existingMutation: PendingMutation,
    _ transaction: InstantStoreTransaction
  ) -> Bool {
    guard existingMutation.transaction.id == transaction.id else { return false }
    let existing = InstantTransportMutation(existingMutation)
    let replay = InstantTransportMutation(
      PendingMutation(
        id: transaction.id,
        createdAt: existingMutation.createdAt,
        transaction: transaction
      )
    )
    return existing.preconditions == replay.preconditions
      && existing.txSteps == replay.txSteps
  }

  /// The local write with each cardinality-one insert that preparing it left invisible (the resident fact carried a
  /// later stamp) restamped just past the newest fact in the store (#296); nil when every insert shows. Other facts keep
  /// their stamps, so an entity's creation time does not move. Deferred attributes are not resident, so they are not
  /// checked.
  static func localWriteStampedToWin(
    _ transaction: InstantStoreTransaction,
    prepared: PreparedStoreMutation,
    deferredAttributeIDs: Set<String>
  ) -> InstantStoreTransaction? {
    var lostSlots: Set<InstantVisibleWriteKey> = []
    for operation in transaction.operations {
      guard case let .insert(triple) = operation,
        !deferredAttributeIDs.contains(triple.attributeID),
        let attribute = prepared.attributes[triple.attributeID],
        attribute.cardinality == .one,
        attribute.valueType != .date,
        case let .one(shown, shownStamp)? = Self.visibleSlot(
          prepared.indexes,
          entityID: triple.entityID,
          attributeID: triple.attributeID
        ),
        shown != triple.value,
        // #1648: a later step of this same write shows, so the write is visible and nothing beat it. Restamping the
        // earlier step made it win over the later one (a create, then an update by lookup, in one transaction). Every
        // write is the outbox tail since #1648; before, a write that tied the tail's time could skip this pass.
        !prepared.indexes.stamp(shownStamp, isOfTransaction: triple.txID)
      else { continue }
      lostSlots.insert(InstantVisibleWriteKey(entityID: triple.entityID, attributeID: triple.attributeID))
    }
    guard !lostSlots.isEmpty else { return nil }
    let newest = prepared.indexes.newestTransactionTimeMilliseconds ?? 0
    let stamp = InstantTimestamp(milliseconds: newest == .max ? newest : newest + 1)
    return InstantStoreTransaction(
      id: transaction.id,
      operations: transaction.operations.map { operation in
        guard case var .insert(triple) = operation,
          lostSlots.contains(InstantVisibleWriteKey(entityID: triple.entityID, attributeID: triple.attributeID))
        else { return operation }
        triple.txTime = stamp
        return .insert(triple)
      }
    )
  }

  /// Keep the durable transaction and its replayed overlay on the same logical timestamp.
  /// Delivery compares these timestamps to suppress genuinely stale writes; rebasing only the
  /// overlay makes the mutation suppress its own wire operations after a refresh or rejection.
  private static func rebaseDurableTransaction(
    in mutation: inout PendingMutation,
    at timestamp: InstantTimestamp
  ) -> [InstantTripleOperation] {
    mutation.transaction.operations = mutation.transaction.operations.map {
      $0.rebased(at: timestamp)
    }
    return mutation.transaction.operations.filter(\.isRebasedLocalWrite)
  }

  /// Upstream Instant keeps server query stores separate and reapplies pending mutations as an
  /// optimistic overlay (`Reactor.dataForQuery` / `_applyOptimisticUpdates`). Swift persists one
  /// materialized store, so it records the exact inverse of this optimistic layer instead.
  static func rollbackTransaction(
    mutationID: String,
    prepared: PreparedStoreMutation
  ) -> InstantStoreTransaction? {
    let changedEntityTriples = prepared.changedEntityTriples
    var operations: [InstantTripleOperation] = []
    for entityID in prepared.result.changedEntityIDs.sorted() {
      let before = prepared.previousChangedEntityTriples[entityID, default: []]
      let after = changedEntityTriples[entityID, default: []]
      // Pure create: one deleteEntity replaces N retract triples (publishGate seed
      // outbox floor — autoresearch #044). Semantics: remove all attrs on entity.
      // A scoped before-image is also empty when a write adds only new facts to an existing
      // entity, so the shortcut needs proof the entity did not exist.
      let entityIsNew = prepared.createdEntityIDs.contains(entityID)
        || prepared.factScope[entityID] == .wholeEntity
      if entityIsNew, before.isEmpty, !after.isEmpty {
        operations.append(.deleteEntity(entityID))
        continue
      }
      let beforeSet = Set(before)
      let afterSet = Set(after)
      operations.append(
        contentsOf:
          after
          .filter { !beforeSet.contains($0) }
          .map(InstantTripleOperation.retract)
      )
      operations.append(
        contentsOf:
          before
          .filter { !afterSet.contains($0) }
          .map(InstantTripleOperation.insert)
      )
    }
    guard !operations.isEmpty else { return nil }
    return InstantStoreTransaction(
      id: "rollback-\(mutationID)",
      operations: operations
    )
  }

  /// Installs one explicit receipt after Runtime has completed semantic
  /// preparation or proved that the transaction has no materializing write steps.
  ///
  /// A nil rollback means the body produced no current local diff. Its explicit
  /// replayable receipt lets delivery, server rebase, and retry replay it if later
  /// authoritative data makes the same body effective.
  private static func installPreparedOptimisticEffect(
    in mutation: inout PendingMutation,
    rollback: InstantStoreTransaction?
  ) {
    mutation.rollbackTransaction = rollback
    mutation.optimisticOverlayState = .applied
    mutation.optimisticEffectReceiptVersion =
      PendingMutation.currentOptimisticEffectReceiptVersion
  }

  @discardableResult
  @concurrent
  public func applyServerTransaction(
    _ transaction: InstantStoreTransaction,
    processedTransactionID: String? = nil,
    receivedAt: InstantTimestamp? = nil
  ) async throws -> InstantServerTransactionApplicationResult {
    try await serverApplyGate.enterUnlessCancelled(operation: #function)
    do {
      try Task.checkCancellation()
      let result = try await performApplyServerTransaction(
        transaction,
        processedTransactionID: processedTransactionID,
        receivedAt: receivedAt
      )
      await serverApplyGate.leave()
      return result.application
    } catch {
      await serverApplyGate.leave()
      throw error
    }
  }

  func applyServerTransactionMergingAttributesForTesting(
    _ transaction: InstantStoreTransaction,
    attributesToMerge: [InstantAttribute],
    liveQueryResultReplacements: [InstantLiveQueryResultReplacement] = [],
    receivedAt: InstantTimestamp? = nil
  ) async throws -> InstantServerTransactionApplicationResult {
    try await serverApplyGate.enterUnlessCancelled(operation: #function)
    do {
      try Task.checkCancellation()
      let result = try await performApplyServerTransaction(
        transaction,
        processedTransactionID: transaction.id,
        receivedAt: receivedAt,
        mergingAttributes: attributesToMerge,
        liveQueryResultReplacements: liveQueryResultReplacements
      )
      await serverApplyGate.leave()
      return result.application
    } catch {
      await serverApplyGate.leave()
      throw error
    }
  }

  /// Captures persistence revisions and the matching hot-store contents as one
  /// short operation-gated transition. Long body paging and optimistic rebase
  /// work happens only after this gate is released.
  ///
  /// A server apply queues with local writes, not behind them: the receiver applies frames in order, so every later
  /// frame, the writes' acknowledgements among them, waits for it, and its commit replays each local write admitted
  /// meanwhile under the gate. In the background lane, under a section written every 25 ms, one apply held the gate
  /// 4,816 ms and a write waited 4,702 ms (`InstantServerApplyOperationGateTests`, 1.9.7's dev run); first come, first
  /// served, it held 196-984 ms.
  private func loadServerApplySeed(
    operationGateAlreadyHeld: Bool
  ) async throws -> InstantServerApplySeed {
    if !operationGateAlreadyHeld {
      try await enterOperationGateUnlessCancelled(operation: "snapshot server apply", priority: .interactive, writes: [])
    }
    do {
      recordActorHop(.persistence)
      let state = try await loadCompactStateSynchronizingStore()
      recordActorHop(.store)
      let preparedStore = try await store.prepare(
        peelingOverlays: [],
        thenApplying: InstantStoreTransaction(
          id: "server-apply-snapshot",
          operations: []
        )
      )
      if !operationGateAlreadyHeld {
        await leaveOperationGate()
      }
      return InstantServerApplySeed(state: state, preparedStore: preparedStore)
    } catch {
      if !operationGateAlreadyHeld {
        await leaveOperationGate()
      }
      throw error
    }
  }

  private func performApplyServerTransaction(
    _ transaction: InstantStoreTransaction,
    processedTransactionID: String?,
    receivedAt: InstantTimestamp?,
    confirmingMutationID: String? = nil,
    mergingAttributes attributesToMerge: [InstantAttribute] = [],
    liveQueryResultReplacements: [InstantLiveQueryResultReplacement] = [],
    liveQueryResultsLimitedAtAttributeRevision: Int64? = nil,
    operationGateAlreadyHeld: Bool = false,
    initialSeed: InstantServerApplySeed? = nil,
    maximumAttempts: Int = 5
  ) async throws -> InstantAppliedServerTransaction {
    // #1006: a caller that keeps the gate after this apply may write anything next.
    defer { if operationGateAlreadyHeld { operationGate.markHolderWrites(nil) } }
    let processedTransactionID = (processedTransactionID ?? transaction.id)
      .trimmingCharacters(in: .whitespacesAndNewlines)
    guard !processedTransactionID.isEmpty else {
      throw validationFailed(
        operation: "apply server transaction",
        message: "Processed transaction id must not be empty.",
        recovery: "Pass the Instant transaction id that has been fully received from the server."
      )
    }
    let transactionID = transaction.id.trimmingCharacters(in: .whitespacesAndNewlines)
    var baseAuthoritativeTransaction = transaction
    baseAuthoritativeTransaction.id = transactionID.isEmpty
      ? processedTransactionID
      : transactionID
    let metadataUpdatedAt = receivedAt ?? configuration.now()
    let confirmingMutationID = confirmingMutationID?
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .nilIfEmpty
    let persistedLiveQueryResults = liveQueryResultReplacements.map {
      InstantPersistedLiveQueryResult(replacement: $0, updatedAt: metadataUpdatedAt)
    }

    // #1128: what the restated results came to (their retractions, and their saves' ownership rows and JSON), worked
    // out from the stored results at a query-result and attribute revision. A retry at the same revisions reuses them:
    // it plans holding the operation gate, and working them out again there decoded and encoded the whole result, 746 ms
    // for the `$files` list's 75,640 facts in #1074's `server-apply` exercise. A local write, which is what makes an
    // attempt stale, moves neither revision; the commit checks the query-result revision again.
    var workedOutRetractions: (revisions: InstantServerApplyRestatedRevisions, value: InstantLiveQueryReplacementRetractions)?
    var workedOutSaves: (revisions: InstantServerApplyRestatedRevisions, value: [InstantPreparedLiveQueryResultSave])?
    var initialSeed = initialSeed
    // #1494: where each attempt before the one that commits went stale, for the gate-held event.
    var staleStages: [InstantServerApplyStaleStage] = []
    applyAttempts: for attemptIndex in 0..<maximumAttempts {
      let attempt = attemptIndex + 1
      // #1383: each attempt, staged body page and commit is progress the acknowledgement deferral can see.
      noteServerApplyProgress()
      // #932: an attempt plans outside the operation gate, and a local write that lands between its seed and its plan
      // makes it stale. While a recording writes, every attempt went stale, and after five the apply ran again holding
      // the gate from seed to commit, so every read and write waited for the whole apply (25
      // `server-apply.exclusive-fallback` events on the phone, 2026-10-22..23). After one stale attempt, the next holds
      // the gate from its seed to its plan only; writes that land after the plan are the appended tail its catch-up
      // replays, as on the first attempt.
      let holdsGateWhilePlanning = attemptIndex > 0 && !operationGateAlreadyHeld
      if holdsGateWhilePlanning {
        try await enterOperationGateUnlessCancelled(operation: "plan server apply", priority: .interactive, writes: [])
      }
      // From entering the gate, so the event reports the hold, not the wait for it.
      let planningStartedAt = ContinuousClock.now
      var planned: InstantServerApplyAttemptPlan?
      planning: do {
        let seed: InstantServerApplySeed
        if let firstSeed = initialSeed {
          seed = firstSeed
          initialSeed = nil
        } else {
          seed = try await loadServerApplySeed(
            operationGateAlreadyHeld: operationGateAlreadyHeld || holdsGateWhilePlanning
          )
        }
        await configuration.onServerApplySeedLoadedForTesting?(operationGateAlreadyHeld || holdsGateWhilePlanning)
        let compactState = seed.state
        let restatedRevisions = InstantServerApplyRestatedRevisions(
          queryResult: compactState.queryResultRevision,
          attribute: compactState.attributeRevision
        )
        var authoritativeTransaction = baseAuthoritativeTransaction
        let changedMergedAttributes: [InstantAttribute]
        if attributesToMerge.isEmpty {
          changedMergedAttributes = []
        } else {
          let currentAttributes = compactState.snapshot.store.attributes
          let previousAttributes = Dictionary(
            uniqueKeysWithValues: currentAttributes.map { ($0.id, $0) }
          )
          var mergedAttributeStore = AttributeStore(attributes: currentAttributes)
          mergedAttributeStore.merge(attributesToMerge)
          changedMergedAttributes = mergedAttributeStore.attributes.filter {
            previousAttributes[$0.id] != $0
          }
        }
        let mergedAttributeCount = changedMergedAttributes.count
        // The restated results' retractions, then their saves, then the retractions' protection, in one read
        // transaction (#1494): three turns on the persistence actor, between which a local write made the attempt
        // stale (#932), and the reads of a retry that reused nothing.
        //
        // #932: the saves (their ownership rows and, when due, their JSON) are worked out here, outside the operation
        // gate, under the revisions the commit checks; it read 7,287 restated facts' rows and encoded their values under
        // the gate on every frame. A frame that changes attributes saves in the commit, as the merged attributes decide
        // each result's nested limits there. #1128: the retractions and saves are kept before the protection, which a
        // local write's outbox revision makes stale, so a first attempt that goes stale there has worked them out for its
        // retry.
        var preparedQueryResults: [InstantPreparedLiveQueryResultSave]?
        // Whether the reduction may run follows from the frame; a global footprint, which the protected retractions can
        // make, still turns it off.
        let reductionMayRun = configuration.reducesServerApplyToAffectedOverlays && mergedAttributeCount == 0
          && confirmingMutationID == nil
        var footprint: InstantServerApplyFootprint
        var reductionRequest: InstantServerApplyReductionRequest?
        var reductionContext: InstantServerApplyReductionLoad?
        // The saves, like the retractions, come from the restated results; a frame that restates none reads nothing.
        if !liveQueryResultReplacements.isEmpty {
          let savesResults = !persistedLiveQueryResults.isEmpty && mergedAttributeCount == 0
          let reusedRetractions = workedOutRetractions.flatMap { $0.revisions == restatedRevisions ? $0.value : nil }
          let reusedSaves = savesResults
            ? workedOutSaves.flatMap { $0.revisions == restatedRevisions ? $0.value : nil } : nil
          let resultsToSave = savesResults && reusedSaves == nil ? persistedLiveQueryResults : nil
          // #1494: the reduction's context is read in the same turn, after the protection. It is a read at the seed's
          // revisions worked out from the frame and the seed alone, like the other three, and its turn of its own was one
          // more place for a local write to land and make the attempt stale.
          let frameOperations = authoritativeTransaction.operations
          let preparedStore = seed.preparedStore
          let turn: InstantServerApplyPlanningTurn = try await withPersistence { persistence in
            let reads = try persistence.serverApplyPlanningReads(
              replacements: liveQueryResultReplacements,
              retractions: reusedRetractions,
              savingResults: resultsToSave,
              resultsLimitedAtAttributeRevision: liveQueryResultsLimitedAtAttributeRevision,
              expectedQueryResultRevision: compactState.queryResultRevision,
              expectedOutboxRevision: compactState.outboxRevision,
              processedTransactionID: processedTransactionID
            )
            guard !reads.isStale, let protectedRetractions = reads.protectedRetractions else {
              return InstantServerApplyPlanningTurn(reads: reads)
            }
            let operations = protectedRetractions + frameOperations
            var current = InstantServerApplyPlanningTurn.Planned(
              operations: operations,
              footprint: Self.serverApplyFootprint(operations: operations)
            )
            if reductionMayRun, !current.footprint.isGlobal {
              let request = Self.serverApplyReductionRequest(operations, preparedStore: preparedStore)
              current.reductionRequest = request
              if case let .context(contextRequest) = request {
                current.reductionContext = try contextRequest.load(
                  in: persistence,
                  state: compactState,
                  processedTransactionID: processedTransactionID
                )
              }
            }
            return InstantServerApplyPlanningTurn(reads: reads, planned: current)
          }
          let gateHeld = operationGateAlreadyHeld || holdsGateWhilePlanning
          if let computed = turn.reads.retractions {
            await configuration.onServerApplyRestatedResultsWorkedOutForTesting?("retractions", gateHeld)
            workedOutRetractions = (restatedRevisions, computed)
          }
          if let prepared = turn.reads.saves {
            await configuration.onServerApplyRestatedResultsWorkedOutForTesting?("saves", gateHeld)
            workedOutSaves = (restatedRevisions, prepared)
          }
          preparedQueryResults = turn.reads.saves ?? reusedSaves
          guard let current = turn.planned else {
            staleStages.append(.planningReads)
            break planning
          }
          authoritativeTransaction.operations = current.operations
          footprint = current.footprint
          reductionRequest = current.reductionRequest
          reductionContext = current.reductionContext
        } else {
          footprint = Self.serverApplyFootprint(operations: authoritativeTransaction.operations)
        }
        // Attribute shape changes can alter every optimistic operation on that attribute, even when
        // refresh-ok carries no triple operation. Treat the schema transition as a global server
        // apply so every active overlay is peeled before canonicalization and replayed afterward.
        if mergedAttributeCount > 0 {
          footprint.isGlobal = true
        }
        // #296: keep only the server facts that can change the authoritative base beneath the pending
        // writes. When what remains touches no entity a surviving pending write touches, the plan peels
        // and replays nothing.
        // Callers see the whole authoritative transaction, including the facts this apply skipped.
        let reportedAuthoritativeTransaction = authoritativeTransaction
        var excludesWatermarkRoots = false
        var receiptPatches: [String: [InstantTriple]] = [:]
        var failureSplice = InstantServerApplyFailureSplice()
        // #932: the path this apply takes, for the gate-held event. The reduction's decline was logged at debug only, so
        // the phone could not say why a frame peeled and replayed ~2,560 pending writes.
        var reductionDecline: InstantServerApplyReductionIneligibility?
        // #1270: the attribute that decided a decline, for the gate-held line. Only the debug-level decline named it, so
        // a device that declined on every frame could not say which slot from its logs.
        var reductionDeclinedAttributeID: String?
        let reductionPath: String
        if !configuration.reducesServerApplyToAffectedOverlays {
          reductionPath = "full rebase: reduction off"
        } else if mergedAttributeCount > 0 {
          reductionPath = "full rebase: attributes changed"
        } else if confirmingMutationID != nil {
          reductionPath = "full rebase: confirming apply"
        } else if footprint.isGlobal {
          reductionPath = "full rebase: global footprint"
        } else if let reduced = try await reducedServerApplyOperations(
          authoritativeTransaction.operations,
          processedTransactionID: processedTransactionID,
          seed: seed,
          request: reductionRequest,
          context: reductionContext,
          declineReason: &reductionDecline,
          declinedAttributeID: &reductionDeclinedAttributeID
        ) {
          authoritativeTransaction.operations = reduced.operations + reduced.commuting
          receiptPatches = reduced.receiptPatches
          failureSplice = reduced.failureSplice
          // A reduced apply changes only entities no surviving pending write touches, so a link it changes is no
          // reason to peel the linked entity's writes. #1378: its commuting facts sit on entities surviving writes do
          // touch, in slots none of them sets or removes, so peeling and replaying those writes could not change them.
          footprint = Self.serverApplyFootprint(operations: reduced.operations, includingReferenceTargets: false)
          excludesWatermarkRoots = true
          reductionPath = "reduced"
        } else if reductionDecline == .revisionChanged, !operationGateAlreadyHeld, !holdsGateWhilePlanning {
          // A local write landed after this attempt's seed, so the whole-component plan would be stale before it was
          // built; the next attempt plans holding the gate.
          staleStages.append(.reductionContext)
          break planning
        } else {
          reductionPath = "full rebase: \(reductionDecline?.rawValue ?? "declined")"
        }
        let hasAuthoritativeStoreChanges =
          !authoritativeTransaction.operations.isEmpty || mergedAttributeCount > 0
        let planID = "server-apply-\(configuration.makeID())"
        let plan: InstantServerApplyPlan
        var firstReversePage: InstantServerApplyBodyPage?
        var didChangeOptimisticEffectMetadataDuringPlanning = false
        // #1494: the plan's begin reads its first reverse body page, in its own transaction, when the plan holds a body
        // and stands on the seed's revisions. Not while a retry holds the gate to plan: that page is read after the
        // gate is left, as before, so no write waits for it.
        let seedRevisions = InstantServerApplyRevisions(
          store: compactState.storeRevision,
          attribute: compactState.attributeRevision,
          outbox: compactState.outboxRevision,
          queryResult: compactState.queryResultRevision
        )
        normalization: while true {
          recordActorHop(.persistence)
          let begun = try await persistence.beginServerApplyPlan(
            id: planID,
            footprint: footprint,
            hasServerOperations: hasAuthoritativeStoreChanges,
            processedTransactionID: processedTransactionID,
            confirmingMutationID: confirmingMutationID,
            confirmingClaimantID: confirmingMutationID == nil
              ? nil
              : automaticDeliveryClaimantID,
            excludesWatermarkRoots: excludesWatermarkRoots,
            receiptPatchMutationIDs: Set(receiptPatches.keys).union(failureSplice.patchedMutationIDs),
            readingFirstReversePageAt: holdsGateWhilePlanning ? nil : seedRevisions
          )
          switch begun.load {
          case let .ready(readyPlan):
            if didChangeOptimisticEffectMetadataDuringPlanning {
              // Live-query retractions were protected before normalization. A
              // row that became normalized, quarantined, or watermarked can
              // change that protection, so discard this body-free plan and
              // rebuild the authoritative transaction from a fresh compact
              // snapshot once all bounded normalization work is complete.
              recordActorHop(.persistence)
              try? await persistence.finishServerApplyPlan(id: readyPlan.id)
              staleStages.append(.normalization)
              break planning
            }
            plan = readyPlan
            firstReversePage = begun.firstReversePage
            break normalization

          case let .normalizationRequired(firstMutationID):
            recordActorHop(.persistence)
            let normalized = try await persistence.normalizeOptimisticEffectMetadata(
              startingAtMutationID: firstMutationID
            )
            if !normalized.normalizedMutationIDs.isEmpty {
              didChangeOptimisticEffectMetadataDuringPlanning = true
              continue normalization
            }
            if normalized.blockedMutationID == firstMutationID {
              recordActorHop(.persistence)
            }
            if normalized.blockedMutationID == firstMutationID,
              try await persistence.isolateUnknownServerApplyMutation(
                id: firstMutationID,
                processedTransactionID: processedTransactionID
              )
            {
              didChangeOptimisticEffectMetadataDuringPlanning = true
              continue normalization
            }
            let error = unknownOptimisticOverlayState(
              id: normalized.blockedMutationID ?? firstMutationID,
              operation: "apply server transaction"
            )
            reportIssue("\(error)")
            throw error
          }
        }
        guard
          plan.expectedStoreRevision == compactState.storeRevision,
          plan.expectedAttributeRevision == compactState.attributeRevision,
          plan.expectedOutboxRevision == compactState.outboxRevision,
          plan.expectedQueryResultRevision == compactState.queryResultRevision
        else {
          recordActorHop(.persistence)
          try? await persistence.finishServerApplyPlan(id: plan.id)
          staleStages.append(.planRevisions)
          break planning
        }
        planned = InstantServerApplyAttemptPlan(
          seed: seed,
          authoritativeTransaction: authoritativeTransaction,
          reportedAuthoritativeTransaction: reportedAuthoritativeTransaction,
          changedMergedAttributes: changedMergedAttributes,
          preparedQueryResults: preparedQueryResults,
          receiptPatches: receiptPatches,
          failureSplice: failureSplice,
          reductionPath: reductionPath,
          reductionDeclinedAttributeID: reductionPath == "reduced" ? nil : reductionDeclinedAttributeID,
          plan: plan,
          firstReversePage: firstReversePage
        )
      } catch {
        if holdsGateWhilePlanning {
          await leaveOperationGate()
        }
        throw error
      }
      let planningHeldMilliseconds = holdsGateWhilePlanning
        ? InstantServerApplyGateTimeline.milliseconds(from: planningStartedAt, to: ContinuousClock.now)
        : 0
      if holdsGateWhilePlanning {
        await leaveOperationGate()
      }
      guard let planned else { continue applyAttempts }
      let seed = planned.seed
      let authoritativeTransaction = planned.authoritativeTransaction
      let reportedAuthoritativeTransaction = planned.reportedAuthoritativeTransaction
      let changedMergedAttributes = planned.changedMergedAttributes
      let mergedAttributeCount = changedMergedAttributes.count
      let preparedQueryResults = planned.preparedQueryResults
      let receiptPatches = planned.receiptPatches
      let failureSplice = planned.failureSplice
      let reductionPath = planned.reductionPath
      let reductionDeclinedAttributeID = planned.reductionDeclinedAttributeID
      let plan = planned.plan
      var firstReversePage = planned.firstReversePage

      var enteredOperationGateForCommit = false
      // Observers refresh after this apply leaves the operation gate (#473); a publication still owed when the apply
      // throws is published on the way out, so observers never miss a committed change.
      var deferredPublication: InstantStorePublicationTicket?
      do {
        // Upstream Reactor rebuilds a server store and then applies optimistic
        // mutations in creation order. Swift's one-store representation first
        // peels only the indexed connected components in reverse order. The
        // durable bodies are copied to SQLite temp staging one bounded page at
        // a time; no component-sized Swift array exists.
        var prepared = seed.preparedStore
        var changedEntityIDs = prepared.result.changedEntityIDs
        // Persistence rewrites exactly the facts every composed step touched.
        var changedFactScope = prepared.factScope.completed(over: prepared.result.changedEntityIDs)
        var reversePosition: InstantOutboxDeliveryPosition?
        var stalePlan = false
        // #1494: a plan that holds no body reads no page, in either pass, and a pass ends at the page that held its last
        // row. A page checks only its own rows, so an empty one reads current whenever it runs; the catch-up and the
        // commit check every row of the plan. The first reverse page may come from the plan's own turn.
        while plan.plannedBodyCount > 0 {
          let page: InstantServerApplyBodyPage
          if let first = firstReversePage {
            firstReversePage = nil
            if let blocker = first.synchronizationBlocker { throw blocker.error(operation: "apply server transaction") }
            page = first
          } else {
            recordActorHop(.persistence)
            page = try await persistence.loadServerApplyBodyPage(
              planID: plan.id,
              direction: .reverse,
              after: reversePosition
            )
          }
          noteServerApplyProgress()
          if page.isStale {
            stalePlan = true
            break
          }
          guard !page.entries.isEmpty else { break }
          for entry in page.entries where entry.isComponentBody {
            // A covered, server-accepted row is already authoritative. The
            // forward pass prunes it; reverse must not attempt to peel an
            // ambiguous historical local-effect receipt first.
            if entry.shouldPruneAtWatermark { continue }
            let mutation = entry.mutation
            let rollback: InstantStoreTransaction
            switch mutation.optimisticEffectReceipt {
            case .unknown:
              throw InstantError(
                code: .persistenceFailed,
                operation: "apply server transaction",
                localID: mutation.id,
                message:
                  "Optimistic mutation '\(mutation.id)' has no durable effect receipt.",
                recovery:
                  "Preserve the row, stop live synchronization, and use an app-owned persistence reset or rebuild instead of guessing its local effect."
              )

            case .noCurrentMaterializedEffect:
              continue

            case let .materialized(materializedRollback):
              // A refused write is removed for good: what it restores is the base as this device knows it, so the
              // server facts applied next must win against it (#296).
              rollback = mutation.status == .failed ? Self.restoredAsBase(materializedRollback) : materializedRollback
            }
            prepared = try await hydrateDeferredValuesForServerApply(
              [rollback],
              over: prepared,
              planID: plan.id
            )
            let peeled = try await store.prepare(rollback, applyingTo: prepared)
            changedEntityIDs.formUnion(peeled.result.changedEntityIDs)
            changedFactScope.formUnion(
              peeled.factScope.completed(over: peeled.result.changedEntityIDs)
            )
            prepared = peeled
          }
          reversePosition = page.nextPosition
          if page.isLast { break }
        }
        if stalePlan {
          recordActorHop(.persistence)
          try? await persistence.finishServerApplyPlan(id: plan.id)
          staleStages.append(.reversePage)
          continue applyAttempts
        }

        // The bounded reverse pass above has now exposed the authoritative base. Only now may a
        // many-to-one schema transition discard siblings; doing it before peeling could discard a
        // confirmed value in favor of a newer optimistic overlay that is about to be removed.
        recordActorHop(.store)
        let schemaPrepared = await store.prepareMergingAttributes(
          attributesToMerge,
          applyingTo: prepared
        )
        changedEntityIDs.formUnion(schemaPrepared.result.changedEntityIDs)
        changedFactScope.formUnion(
          schemaPrepared.factScope.completed(over: schemaPrepared.result.changedEntityIDs)
        )
        prepared = schemaPrepared

        // A reduced apply removes refused writes itself: each slot a refused write changed and no surviving write
        // replaced goes back to its before-image in the store, as the full rebase's replay would leave it.
        if !failureSplice.storeOperations.isEmpty {
          let splice = InstantStoreTransaction(
            id: "\(plan.id)-failure-splice",
            operations: failureSplice.storeOperations
          )
          prepared = try await hydrateDeferredValuesForServerApply([splice], over: prepared, planID: plan.id)
          recordActorHop(.store)
          let spliced = try await store.prepare(splice, applyingTo: prepared)
          changedEntityIDs.formUnion(spliced.result.changedEntityIDs)
          changedFactScope.formUnion(spliced.factScope.completed(over: spliced.result.changedEntityIDs))
          prepared = spliced
        }

        var authoritativeCoverage: InstantAuthoritativeWriteCoverage?
        if !authoritativeTransaction.operations.isEmpty {
          prepared = try await hydrateDeferredValuesForServerApply(
            [authoritativeTransaction],
            over: prepared,
            planID: plan.id
          )
          let appliedServer = try await store.prepare(
            authoritativeTransaction,
            applyingTo: prepared,
            insertReplayPolicy: .preserveExactResident
          )
          changedEntityIDs.formUnion(appliedServer.result.changedEntityIDs)
          changedFactScope.formUnion(
            appliedServer.factScope.completed(over: appliedServer.result.changedEntityIDs)
          )
          authoritativeCoverage = InstantAuthoritativeWriteCoverage(
            operations: authoritativeTransaction.operations,
            attributes: appliedServer.attributes,
            previousChangedEntityTriples: appliedServer.previousChangedEntityTriples,
            changedEntityTriples: appliedServer.changedEntityTriples
          )
          prepared = appliedServer
        }

        var confirmedMutation: PendingMutation?
        var forwardPosition: InstantOutboxDeliveryPosition?
        var stagedReceiptPatchIDs: Set<String> = []
        while plan.plannedBodyCount > 0 {
          recordActorHop(.persistence)
          let page = try await persistence.loadServerApplyBodyPage(
            planID: plan.id,
            direction: .forward,
            after: forwardPosition
          )
          noteServerApplyProgress()
          if page.isStale {
            stalePlan = true
            break
          }
          guard !page.entries.isEmpty else { break }
          var dispositions: [InstantServerApplyStagedDisposition] = []
          dispositions.reserveCapacity(page.entries.count)
          for entry in page.entries {
            var mutation = entry.mutation
            if entry.shouldPruneAtWatermark {
              dispositions.append(.remove(mutationID: mutation.id))
              continue
            }
            if entry.shouldConfirm {
              mutation.status = .confirmed
              mutation.failureMessage = nil
              mutation.failure = nil
              mutation.confirmationSource = .manual
              confirmedMutation = mutation
            }
            if !entry.isComponentBody, failureSplice.removedFailedIDs.contains(mutation.id), mutation.status == .failed {
              // A refused write the reduction removes itself: the full rebase's forward pass drops its overlay the same way.
              mutation.rollbackTransaction = nil
              mutation.optimisticOverlayState = .removed
              stagedReceiptPatchIDs.insert(mutation.id)
              dispositions.append(.update(mutation))
              continue
            }
            if !entry.isComponentBody,
              receiptPatches[mutation.id] != nil || failureSplice.receiptRebases[mutation.id] != nil
            {
              // A refused write beneath this one is removed (its before-image becomes this write's), and the server
              // changed these slots beneath it. The full rebase would replay it over that base and record the result as
              // its receipt; nothing it shows changes.
              if let rebase = failureSplice.receiptRebases[mutation.id] {
                guard let spliced = Self.rollbackTransaction(
                  of: mutation,
                  rebasedOnto: rebase.baseFacts,
                  absentSlots: rebase.absentSlots,
                  attributes: prepared.attributes
                ) else {
                  throw InstantError(
                    code: .persistenceFailed,
                    operation: "apply server transaction",
                    localID: mutation.id,
                    message: "Optimistic mutation '\(mutation.id)' lost the receipt its refused predecessor was removed into.",
                    recovery: "Retry the server apply; the plan is revalidated from a fresh snapshot."
                  )
                }
                Self.installPreparedOptimisticEffect(in: &mutation, rollback: spliced)
              }
              guard let patched = Self.rollbackTransaction(
                of: mutation,
                rebasedOnto: receiptPatches[mutation.id] ?? [],
                attributes: prepared.attributes
              ) else {
                throw InstantError(
                  code: .persistenceFailed,
                  operation: "apply server transaction",
                  localID: mutation.id,
                  message: "Optimistic mutation '\(mutation.id)' lost the receipt its server-apply patch was planned for.",
                  recovery: "Retry the server apply; the plan is revalidated from a fresh snapshot."
                )
              }
              Self.installPreparedOptimisticEffect(in: &mutation, rollback: patched)
              stagedReceiptPatchIDs.insert(mutation.id)
              dispositions.append(.update(mutation))
              continue
            }
            guard entry.isComponentBody else {
              dispositions.append(.update(mutation))
              continue
            }
            if mutation.status == .failed {
              mutation.rollbackTransaction = nil
              mutation.optimisticOverlayState = .removed
              dispositions.append(.update(mutation))
              continue
            }
            if mutation.status == .confirmed,
              mutation.confirmationSource == .serverTransport,
              mutation.serverTransactionID == nil,
              authoritativeCoverage?.covers(mutation.transaction.operations) == true
            {
              dispositions.append(.remove(mutationID: mutation.id))
              continue
            }

            let newestServerTimestamp =
              prepared.indexes.newestTransactionTimeMilliseconds ?? 0
            let optimisticTimestamp = InstantTimestamp(
              milliseconds: newestServerTimestamp == Int64.max
                ? newestServerTimestamp
                : newestServerTimestamp + 1
            )
            let operations = Self.rebaseDurableTransaction(
              in: &mutation,
              at: optimisticTimestamp
            )
            var replayRollback: InstantStoreTransaction?
            if !operations.isEmpty {
              let replayTransaction = InstantStoreTransaction(
                id: mutation.transaction.id,
                operations: operations
              )
              prepared = try await hydrateDeferredValuesForServerApply(
                [replayTransaction],
                over: prepared,
                planID: plan.id
              )
              let replay = try await store.prepare(
                replayTransaction,
                applyingTo: prepared
              )
              changedEntityIDs.formUnion(replay.result.changedEntityIDs)
              changedFactScope.formUnion(
                replay.factScope.completed(over: replay.result.changedEntityIDs)
              )
              replayRollback = Self.rollbackTransaction(
                mutationID: mutation.id,
                prepared: replay
              )
              prepared = replay
            }
            Self.installPreparedOptimisticEffect(
              in: &mutation,
              rollback: replayRollback
            )
            dispositions.append(.update(mutation))
          }
          recordActorHop(.persistence)
          try await persistence.stageServerApplyBodyPage(
            planID: plan.id,
            dispositions: dispositions
          )
          forwardPosition = page.nextPosition
          if page.isLast { break }
        }
        // Every receipt patch must have reached its row; a target that left the plan means the outbox moved.
        if stalePlan
          || stagedReceiptPatchIDs != Set(receiptPatches.keys).union(failureSplice.patchedMutationIDs)
        {
          recordActorHop(.persistence)
          try? await persistence.finishServerApplyPlan(id: plan.id)
          staleStages.append(stalePlan ? .forwardPage : .receiptPatches)
          continue applyAttempts
        }

        await configuration.onServerApplyPreparedBeforeCommitForTesting?(plan.id)

        // Local writes admitted while the long server preparation ran are a
        // durable optimistic tail, not a reason to discard all completed
        // work. Snapshot that exact append-only tail under the operation gate,
        // replay it over the prepared server result, and regenerate each
        // rollback receipt before the one atomic commit. At most one already-
        // large tail is replayed after releasing local admission. The next
        // pass is a forced, page-bounded drain under the gate. A further append
        // from another Runtime abandons this plan after bounded work.
        var catchUpTail = plan.baselineOutboxTail
        var catchUpOutboxRowCount = plan.baselineOutboxRowCount
        var outsideOperationGateReplayCount = 0
        var catchUpReplayCount = 0
        var catchUpBodyCount = 0
        var didCatchUpLocalMutations = false
        var gateTimeline = InstantServerApplyGateTimeline(enteredAt: ContinuousClock.now)
        catchUp: while true {
          if !operationGateAlreadyHeld, !enteredOperationGateForCommit {
            // With local writes, not behind them: each write admitted while it waits is one more to replay here.
            await enterOperationGate(operation: "catch up server apply", priority: .interactive, writes: [])
            enteredOperationGateForCommit = true
            gateTimeline = InstantServerApplyGateTimeline(enteredAt: ContinuousClock.now)
          }
          operationGate.markHolderPhase("catch up local writes")
          // #1006: nothing reaches the store's tables before the commit below, so a hydration that read without the gate
          // need not wait for this apply until then.
          operationGate.markHolderWrites([])
          recordActorHop(.persistence)
          let catchUpLoad = try await persistence
            .extendServerApplyPlanWithAppendedLocalMutations(
              planID: plan.id,
              after: catchUpTail,
              baselineOutboxRowCount: catchUpOutboxRowCount
            )
          let catchUp: InstantServerApplyCatchUp
          switch catchUpLoad {
          case .stale:
            stalePlan = true
            break catchUp
          case let .ready(readyCatchUp):
            catchUp = readyCatchUp
          }
          guard catchUp.appendedBodyCount > 0 else { break catchUp }
          guard
            catchUpReplayCount
              < InstantServerApplyCatchUpLimits.maximumReplayCountPerPlan
          else {
            stalePlan = true
            break catchUp
          }
          catchUpReplayCount += 1

          let shouldReplayOutsideOperationGate =
            !operationGateAlreadyHeld
            && outsideOperationGateReplayCount
              < InstantServerApplyCatchUpLimits.maximumOutsideOperationGateReplayCount
            && (
              catchUp.appendedBodyCount
                > InstantServerApplyCatchUpLimits.maximumBodyCountWhileHoldingOperationGate
                || catchUp.appendedBodyByteCount
                  > InstantServerApplyCatchUpLimits.maximumBodyBytesWhileHoldingOperationGate
            )
          if shouldReplayOutsideOperationGate, enteredOperationGateForCommit {
            outsideOperationGateReplayCount += 1
            await leaveOperationGate()
            enteredOperationGateForCommit = false
          }

          var catchUpPosition = catchUp.previousTail
          var replayedBodyCount = 0
          var replayedBodyByteCount = 0
          while replayedBodyCount < catchUp.appendedBodyCount {
            recordActorHop(.persistence)
            let page = try await persistence.loadServerApplyBodyPage(
              planID: plan.id,
              direction: .forward,
              after: catchUpPosition
            )
            noteServerApplyProgress()
            if page.isStale {
              stalePlan = true
              break
            }
            guard !page.entries.isEmpty else {
              throw InstantError(
                code: .persistenceFailed,
                operation: "catch up server transaction",
                localID: processedTransactionID,
                message:
                  "The durable optimistic tail ended before every appended mutation was replayed.",
                recovery:
                  "Preserve the outbox and retry after reloading the local cache."
              )
            }
            var dispositions: [InstantServerApplyStagedDisposition] = []
            dispositions.reserveCapacity(page.entries.count)
            for entry in page.entries {
              guard entry.isComponentBody,
                !entry.shouldPruneAtWatermark,
                !entry.shouldConfirm,
                entry.mutation.status == .pending
              else {
                stalePlan = true
                break
              }
              var mutation = entry.mutation
              let newestServerTimestamp =
                prepared.indexes.newestTransactionTimeMilliseconds ?? 0
              let optimisticTimestamp = InstantTimestamp(
                milliseconds: newestServerTimestamp == Int64.max
                  ? newestServerTimestamp
                  : newestServerTimestamp + 1
              )
              let operations = Self.rebaseDurableTransaction(
                in: &mutation,
                at: optimisticTimestamp
              )
              var replayRollback: InstantStoreTransaction?
              if !operations.isEmpty {
                let replayTransaction = InstantStoreTransaction(
                  id: mutation.transaction.id,
                  operations: operations
                )
                prepared = try await hydrateDeferredValuesForServerApply(
                  [replayTransaction],
                  over: prepared,
                  planID: plan.id
                )
                let replay = try await store.prepare(
                  replayTransaction,
                  applyingTo: prepared
                )
                changedEntityIDs.formUnion(replay.result.changedEntityIDs)
                changedFactScope.formUnion(
                  replay.factScope.completed(over: replay.result.changedEntityIDs)
                )
                replayRollback = Self.rollbackTransaction(
                  mutationID: mutation.id,
                  prepared: replay
                )
                prepared = replay
              }
              Self.installPreparedOptimisticEffect(
                in: &mutation,
                rollback: replayRollback
              )
              dispositions.append(.update(mutation))
            }
            if stalePlan { break }
            recordActorHop(.persistence)
            try await persistence.stageServerApplyBodyPage(
              planID: plan.id,
              dispositions: dispositions
            )
            replayedBodyCount += page.entries.count
            replayedBodyByteCount += page.decodedBodyByteCount
            catchUpPosition = page.nextPosition
          }
          if stalePlan { break catchUp }
          guard replayedBodyCount == catchUp.appendedBodyCount,
            replayedBodyByteCount == catchUp.appendedBodyByteCount,
            catchUpPosition == catchUp.currentTail
          else {
            throw InstantError(
              code: .persistenceFailed,
              operation: "catch up server transaction",
              localID: processedTransactionID,
              message:
                "The bounded optimistic tail did not match its SQLite staging envelope.",
              recovery:
                "Preserve the outbox and retry after reloading the local cache."
            )
          }
          catchUpTail = catchUp.currentTail
          catchUpOutboxRowCount = catchUp.currentOutboxRowCount
          catchUpBodyCount += catchUp.appendedBodyCount
          didCatchUpLocalMutations = true
          if shouldReplayOutsideOperationGate {
            await configuration.onServerApplyCatchUpReplayedOutsideOperationGateForTesting?(
              catchUp.appendedBodyCount
            )
          }
          await configuration.onServerApplyCatchUpReplayedForTesting?(
            catchUpReplayCount,
            catchUp.appendedBodyCount
          )
        }
        if stalePlan {
          if enteredOperationGateForCommit {
            await leaveOperationGate()
            enteredOperationGateForCommit = false
          }
          recordActorHop(.persistence)
          try? await persistence.finishServerApplyPlan(id: plan.id)
          staleStages.append(.catchUp)
          continue applyAttempts
        }

        // Every local transaction publishes a hot-store sequence even when it
        // has no currently materializing operation (for example rule params).
        // The final zero-tail proof is still under the operation gate, so this
        // is the exact next sequence after every caught-up local publication.
        recordActorHop(.store)
        prepared.sequence = await store.currentSequence() + 1

        let preparedForCommit = PreparedStoreMutation(
          result: InstantStoreMutationResult(
            transactionID: authoritativeTransaction.id,
            changedEntityIDs: changedEntityIDs,
            tripleCount: prepared.indexes.tripleCount,
            emissions: []
          ),
          sequence: prepared.sequence,
          attributes: prepared.attributes,
          indexes: prepared.indexes,
          factScope: changedFactScope
        )
        // A removed refused write can change the store even when every server fact was dropped.
        let changesMaterializedStore =
          !authoritativeTransaction.operations.isEmpty || mergedAttributeCount > 0
          || !failureSplice.storeOperations.isEmpty
        gateTimeline.catchUpEndedAt = ContinuousClock.now
        // #1006: the commit writes these entities' facts, and a hydration that read any of them waits for the store
        // commit; a refused write's removal or an attribute merge can reach further, so those name none.
        operationGate.markHolderWrites(
          failureSplice.storeOperations.isEmpty && mergedAttributeCount == 0
            ? preparedForCommit.result.changedEntityIDs : nil
        )
        operationGate.markHolderPhase("commit plan")
        noteServerApplyProgress()
        recordActorHop(.persistence)
        guard let commit = try await persistence.commitServerApplyPlan(
          planID: plan.id,
          changedEntityTriples: preparedForCommit.changedEntityTriples,
          changedFactScope: preparedForCommit.factScope,
          mergingAttributes: changedMergedAttributes,
          queryResults: persistedLiveQueryResults,
          preparedQueryResults: preparedQueryResults,
          storeChanged: changesMaterializedStore || didCatchUpLocalMutations,
          metadataKey: processedTransactionIDMetadataKey,
          metadataValue: processedTransactionID,
          metadataUpdatedAt: metadataUpdatedAt
        ) else {
          if enteredOperationGateForCommit {
            await leaveOperationGate()
            enteredOperationGateForCommit = false
          }
          recordActorHop(.persistence)
          try? await persistence.finishServerApplyPlan(id: plan.id)
          staleStages.append(.commit)
          continue applyAttempts
        }

        gateTimeline.commitEndedAt = ContinuousClock.now
        // When this apply took the gate itself, the store commits under it and its observers refresh after the
        // release (#473); a caller that already holds the gate publishes at once, as before.
        let publishesAfterLeavingGate = enteredOperationGateForCommit
        operationGate.markHolderPhase(publishesAfterLeavingGate ? "commit store" : "publish store")
        recordActorHop(.store)
        let requiresPreparedStoreInstallation =
          changesMaterializedStore || didCatchUpLocalMutations
        var committedResult: InstantStoreMutationResult
        if requiresPreparedStoreInstallation {
          if publishesAfterLeavingGate {
            let committed = await store.commitDeferringPublication(
              preparedForCommit,
              installingLiveQueryPageInfo: liveQueryResultReplacements
            )
            committedResult = committed.prepared.result
            deferredPublication = committed.publication
          } else {
            committedResult = await store.commitAndPublish(
              preparedForCommit,
              installingLiveQueryPageInfo: liveQueryResultReplacements
            ).result
          }
          installedStoreRevisions.install(
            storeRevision: commit.expectedStoreRevision + (commit.didChangeStore ? 1 : 0),
            attributeRevision: commit.expectedAttributeRevision
              + (commit.didChangeAttributes ? 1 : 0)
          )
        } else if publishesAfterLeavingGate {
          deferredPublication = await store.deferLiveQueryPageInfoPublication(liveQueryResultReplacements)
          committedResult = preparedForCommit.result
        } else {
          let emissions = await store.installLiveQueryPageInfo(
            liveQueryResultReplacements,
            publishing: true
          )
          var pageInfoResult = preparedForCommit.result
          pageInfoResult.emissions = emissions
          committedResult = pageInfoResult
        }

        gateTimeline.publishEndedAt = ContinuousClock.now
        operationGate.markHolderPhase("patch resident outbox")
        // #1006: the store holds what SQLite does again.
        operationGate.markHolderWrites([])
        // #932: the resident outbox holds only the claimed delivery window (a cold start holds none), and a row it does
        // not hold is a no-op for `replaceIfPresent` and `remove(id:)`, so only its rows are read. Reading and decoding
        // every staged row, one outbox hop each, cost 0.8-1.3 s of this gate at the phone's 2,560 pending. The gate is
        // held, so the window cannot change while it is patched.
        recordActorHop(.outbox)
        let residentMutationIDs = await outbox.residentMutationIDs()
        var patchPosition: InstantOutboxDeliveryPosition?
        while !residentMutationIDs.isEmpty {
          recordActorHop(.persistence)
          let patch = try await persistence.loadServerApplyResidentPatchPage(
            planID: plan.id,
            among: residentMutationIDs,
            after: patchPosition
          )
          guard !patch.removedMutationIDs.isEmpty || !patch.replacementMutations.isEmpty
          else { break }
          recordActorHop(.outbox)
          await outbox.patch(removing: patch.removedMutationIDs, replacingPresent: patch.replacementMutations)
          patchPosition = patch.nextPosition
          // #1494: the page that held the last staged resident row ends the pass; the gate is held here.
          if patch.isLast { break }
        }
        gateTimeline.patchEndedAt = ContinuousClock.now
        operationGate.markHolderPhase("finish plan")
        // #1494: the plan's end and the connection status read in one turn, as a transact reads the status its save
        // changed (#403); they were two turns, both holding the gate. A status that cannot be read is not published.
        let statusKeys = connectionStatusKeys
        let committedPendingMutationCount = commit.pendingMutationCount
        let statusInputs: InstantConnectionStatusInputs? = try await withPersistence { persistence in
          try persistence.finishServerApplyPlan(id: plan.id)
          return try? Self.connectionStatusInputs(
            in: persistence,
            keys: statusKeys,
            knownPendingMutationCount: committedPendingMutationCount
          )
        }
        if let statusInputs {
          await publishConnectionStatus(from: statusInputs)
        } else {
          forgetConnectionStatusInputs()
        }
        if !publishesAfterLeavingGate, let confirmedMutation {
          await publishMutationLifecycle(confirmedMutation)
        }
        await recordServerApplyGateTimeline(
          gateTimeline,
          endedAt: ContinuousClock.now,
          processedTransactionID: processedTransactionID,
          pendingMutationCount: commit.pendingMutationCount,
          catchUpReplayCount: catchUpReplayCount,
          catchUpBodyCount: catchUpBodyCount,
          changedEntityCount: changedEntityIDs.count,
          path: reductionPath,
          declinedAttributeID: reductionDeclinedAttributeID,
          attempt: attempt,
          heldFromSeed: operationGateAlreadyHeld,
          planningHeldMilliseconds: planningHeldMilliseconds,
          staleStages: staleStages,
          plan: plan,
          commitTiming: commit.timing
        )
        if enteredOperationGateForCommit {
          await leaveOperationGate()
          enteredOperationGateForCommit = false
        }
        if let publication = deferredPublication {
          deferredPublication = nil
          recordActorHop(.store)
          committedResult.emissions = await store.publishCommittedChanges(publication)
        }
        // The confirmed write's lifecycle follows the store's observers, as it did under the gate.
        if publishesAfterLeavingGate, let confirmedMutation {
          await publishMutationLifecycle(confirmedMutation)
        }
        let application = InstantServerTransactionApplicationResult(
          mutation: committedResult,
          syncState: InstantSyncState(processedTransactionID: processedTransactionID),
          pendingMutationCount: commit.pendingMutationCount
        )
        return InstantAppliedServerTransaction(
          transaction: reportedAuthoritativeTransaction,
          application: application,
          confirmedMutation: confirmedMutation,
          mergedAttributeCount: mergedAttributeCount
        )
      } catch {
        if enteredOperationGateForCommit {
          await leaveOperationGate()
        }
        if let publication = deferredPublication {
          recordActorHop(.store)
          _ = await store.publishCommittedChanges(publication)
        }
        recordActorHop(.persistence)
        try? await persistence.finishServerApplyPlan(id: plan.id)
        throw error
      }
    }

    if !operationGateAlreadyHeld {
      // #303: each optimistic attempt prepares outside the operation gate, and this runtime's own local writes landed
      // between its seed and its plan every time (dictation that keeps writing beneath a large frame). Since #932 the
      // attempts after the first plan holding the gate, so this runs only when the outbox moved in other ways (a
      // claim or a refusal beneath a long apply) five times over. Throwing here
      // ended the live receive loop: the reconnect re-sent in-flight writes, and the server refused them as replays.
      // Apply once more holding the operation gate from seed to commit, so local writes wait and this transaction
      // lands. A peer runtime writing the same file is not held by this gate; if it still moves the store, the single
      // exclusive attempt is stale too and the apply throws, bounded as before.
      let exclusiveStartedAt = ContinuousClock.now
      try await enterOperationGateUnlessCancelled(operation: "apply server transaction exclusively")
      InstantDiagnostics.shared.record(
        .warning,
        subsystem: "instant-swift-data-core",
        category: "server-apply",
        event: "server-apply.exclusive-fallback",
        message:
          "Local writes changed the store during every optimistic server-apply attempt, so this one applies while local writes wait.",
        metadata: [
          "processedTransactionID": processedTransactionID,
          "optimisticAttemptCount": String(maximumAttempts),
          // #1494: where each optimistic attempt went stale.
          "staleStages": staleStages.map(\.rawValue).joined(separator: ","),
        ]
      )
      do {
        let applied = try await performApplyServerTransaction(
          transaction,
          processedTransactionID: processedTransactionID,
          receivedAt: receivedAt,
          confirmingMutationID: confirmingMutationID,
          mergingAttributes: attributesToMerge,
          liveQueryResultReplacements: liveQueryResultReplacements,
          liveQueryResultsLimitedAtAttributeRevision: liveQueryResultsLimitedAtAttributeRevision,
          operationGateAlreadyHeld: true,
          maximumAttempts: 1
        )
        await leaveOperationGate()
        recordExclusiveServerApply(processedTransactionID: processedTransactionID, startedAt: exclusiveStartedAt, error: nil)
        return applied
      } catch {
        await leaveOperationGate()
        recordExclusiveServerApply(processedTransactionID: processedTransactionID, startedAt: exclusiveStartedAt, error: error)
        throw error
      }
    }
    throw serverTransactionChangedDuringPersistence(id: processedTransactionID)
  }

  /// How long the exclusive server-apply fallback held local writes, from its wait for the operation gate to release.
  private func recordExclusiveServerApply(
    processedTransactionID: String,
    startedAt: ContinuousClock.Instant,
    error: Error?
  ) {
    let elapsed = startedAt.duration(to: ContinuousClock.now)
    let milliseconds = elapsed.components.seconds * 1_000 + elapsed.components.attoseconds / 1_000_000_000_000_000
    InstantDiagnostics.shared.record(
      error == nil ? .info : .warning,
      subsystem: "instant-swift-data-core",
      category: "server-apply",
      event: "server-apply.exclusive-fallback-finished",
      message: error == nil
        ? "The exclusive server apply landed."
        : "The exclusive server apply failed too.",
      metadata: [
        "processedTransactionID": processedTransactionID,
        "elapsedMilliseconds": String(milliseconds),
        "outcome": error == nil ? "applied" : "failed",
      ]
    )
  }

  private static func serverApplyFootprint(
    operations: [InstantTripleOperation],
    includingReferenceTargets: Bool = true
  ) -> InstantServerApplyFootprint {
    var entityIDs: Set<String> = []
    var isGlobal = false
    for operation in operations {
      switch operation {
      case let .merge(triple), let .insert(triple), let .retract(triple):
        entityIDs.insert(triple.entityID)
        switch triple.value {
        case let .ref(targetEntityID):
          if includingReferenceTargets { entityIDs.insert(targetEntityID) }
        case .lookupRef:
          isGlobal = true
        case .null, .string, .number, .bool, .date, .json:
          break
        }

      case let .deleteEntity(entityID), let .deleteEntityInNamespace(entityID, _),
        let .requireEntityMissing(entityID, _), let .requireEntityExists(entityID, _):
        entityIDs.insert(entityID)

      case let .requireTripleExists(entityID, _, value):
        entityIDs.insert(entityID)
        if case let .ref(targetEntityID) = value {
          entityIDs.insert(targetEntityID)
        } else if case .lookupRef = value {
          isGlobal = true
        }

      case .mergeByLookup, .insertByLookup, .retractByLookup,
        .deleteEntityByLookup, .requireEntityMissingByLookup,
        .requireEntityExistsByLookup, .ruleParams, .ruleParamsByLookup:
        isGlobal = true
      }
    }
    return InstantServerApplyFootprint(entityIDs: entityIDs, isGlobal: isGlobal)
  }

  /// Keeps only the server facts of one apply that can change the authoritative base beneath the pending writes
  /// (#296), or returns nil when the whole-component rebase must run.
  ///
  /// Upstream `Reactor.js` keeps each query's server result in its own store and reapplies every pending mutation on
  /// top of it (`dataForQuery`, `_applyOptimisticUpdates`). Swift keeps one materialized store and peels and replays
  /// the connected component instead, which reproduces the same store whenever every server fact already holds beneath
  /// the overlays. While a large outbox drains, nearly every frame is of that kind: the server restates the writes this
  /// device made. Recording 023's iPhone peeled and replayed 2,487 writes for each one, 22-25 s apiece.
  ///
  /// A fact on an entity that no surviving pending write touches applies exactly as the full rebase applies it, and is
  /// skipped when it already holds. A fact on an entity a surviving write touches:
  /// - When no surviving write inserts its slot, pending writes can only remove from the slot, so the store holds a
  ///   subset of the base, and a fact the store holds holds in the base. Otherwise the full rebase runs.
  /// - When every surviving writer replaces the cardinality-one slot and the store shows the latest one, the base value
  ///   lives only in the first writer's before-image. A fact equal to it is skipped. A different one (the server
  ///   applied a write whose answer is still in flight, a replay, or another device's write) becomes that receipt's
  ///   new before-image: the one change the full rebase would make there.
  /// Anything else, and any outbox state the full rebase treats specially, returns nil.
  ///
  /// `request` and `context` are what the planning turn already worked out and read for these operations (#1494); nil
  /// works them out here, and reads the context in a turn of its own.
  private func reducedServerApplyOperations(
    _ operations: [InstantTripleOperation],
    processedTransactionID: String,
    seed: InstantServerApplySeed,
    request: InstantServerApplyReductionRequest? = nil,
    context preloadedContext: InstantServerApplyReductionLoad? = nil,
    declineReason: inout InstantServerApplyReductionIneligibility?,
    declinedAttributeID: inout String?
  ) async throws -> (
    operations: [InstantTripleOperation],
    receiptPatches: [String: [InstantTriple]],
    commuting: [InstantTripleOperation],
    failureSplice: InstantServerApplyFailureSplice
  )? {
    func declined(
      _ reason: InstantServerApplyReductionIneligibility,
      fact: InstantTriple? = nil
    ) -> (
      operations: [InstantTripleOperation],
      receiptPatches: [String: [InstantTriple]],
      commuting: [InstantTripleOperation],
      failureSplice: InstantServerApplyFailureSplice
    )? {
      declineReason = reason
      declinedAttributeID = fact?.attributeID
      var metadata = ["reason": reason.rawValue, "operationCount": String(operations.count)]
      if let fact {
        metadata["entityID"] = fact.entityID
        metadata["attributeID"] = fact.attributeID
      }
      InstantDiagnostics.shared.record(
        .debug,
        subsystem: "instant-swift-data-core",
        category: "server-apply",
        event: "server-apply.reduction-declined",
        message: "A server apply peels and replays its component: \(reason.rawValue).",
        metadata: metadata,
        correlationID: processedTransactionID
      )
      return nil
    }
    let contextRequest: InstantServerApplyReductionContextRequest
    switch request ?? Self.serverApplyReductionRequest(operations, preparedStore: seed.preparedStore) {
    case .unsupported:
      return declined(.unsupportedOperation)
    case .noSlots:
      return (operations, [:], [], InstantServerApplyFailureSplice())
    case let .context(named):
      contextRequest = named
    }
    let load: InstantServerApplyReductionLoad
    if let preloadedContext {
      load = preloadedContext
    } else {
      let state = seed.state
      load = try await withPersistence { persistence in
        try contextRequest.load(in: persistence, state: state, processedTransactionID: processedTransactionID)
      }
    }
    guard case var .ready(context) = load else {
      if case let .ineligible(reason) = load { return declined(reason) }
      return nil
    }
    // Refused writes still on the store are removed by the reduction itself, before the frame is classified against
    // the store and receipts they leave behind.
    guard let failureSplice = Self.failureSplice(context: context, attributes: seed.preparedStore.attributes) else {
      return declined(.failedOverlay)
    }
    for (mutationID, rebase) in failureSplice.receiptRebases {
      guard var body = context.bodies[mutationID],
        let spliced = Self.rollbackTransaction(
          of: body,
          rebasedOnto: rebase.baseFacts,
          absentSlots: rebase.absentSlots,
          attributes: seed.preparedStore.attributes
        )
      else { return declined(.failedOverlay) }
      Self.installPreparedOptimisticEffect(in: &body, rollback: spliced)
      context.bodies[mutationID] = body
    }
    // Deferred values (Scribe's segment text and words) are not resident, so the store cannot show them until they are
    // hydrated, as the full rebase hydrates them before applying the same facts.
    var classified = seed.preparedStore
    let policy = configuration.deferredValueResidency
    if policy.isEnabled {
      var deferredEntityIDs: Set<String> = []
      for operation in operations + failureSplice.storeOperations {
        switch operation {
        case let .insert(triple), let .retract(triple):
          if policy.attributeIDs.contains(triple.attributeID) { deferredEntityIDs.insert(triple.entityID) }
        default:
          continue
        }
      }
      if !deferredEntityIDs.isEmpty {
        recordActorHop(.persistence)
        let deferredTriples = try await persistence.loadDeferredValues(
          attributeIDs: policy.attributeIDs,
          entityIDs: deferredEntityIDs
        )
        if !deferredTriples.isEmpty {
          recordActorHop(.store)
          classified = try await store.prepare(
            InstantStoreTransaction(
              id: "server-apply-reduction-\(processedTransactionID)-deferred-hydration",
              operations: deferredTriples.map(InstantTripleOperation.insert)
            ),
            applyingTo: classified
          )
        }
      }
    }
    if !failureSplice.storeOperations.isEmpty {
      let splice = InstantStoreTransaction(
        id: "server-apply-reduction-\(processedTransactionID)-failure-splice",
        operations: failureSplice.storeOperations
      )
      classified = try await hydrateDeferredValuesForServerApply(
        [splice],
        over: classified,
        planID: "server-apply-reduction-\(processedTransactionID)"
      )
      recordActorHop(.store)
      classified = try await store.prepare(splice, applyingTo: classified)
    }
    switch Self.reducedServerApplyOperations(
      operations,
      context: context,
      attributes: classified.attributes,
      indexes: classified.indexes
    ) {
    case let .reduced(reduced, receiptPatches, commuting):
      return (reduced, receiptPatches, commuting, failureSplice)
    case let .declined(reason, fact):
      return declined(reason, fact: fact)
    }
  }

  /// What the reduction reads for `operations`, from the operations and the seed's store alone (#1494): it runs inside
  /// the planning turn on the persistence actor, which then reads the context it names.
  private static func serverApplyReductionRequest(
    _ operations: [InstantTripleOperation],
    preparedStore: PreparedStoreMutation
  ) -> InstantServerApplyReductionRequest {
    var slots: [String: Set<String>] = [:]
    for operation in operations {
      switch operation {
      case let .insert(triple), let .retract(triple):
        slots[triple.entityID, default: []].insert(triple.attributeID)
        switch triple.value {
        case let .ref(targetEntityID):
          slots[targetEntityID, default: []] = slots[targetEntityID, default: []]
        case .lookupRef:
          return .unsupported
        case .null, .string, .number, .bool, .date, .json:
          break
        }
      default:
        return .unsupported
      }
    }
    guard !slots.isEmpty else { return .noSlots }
    let reverseLinkSlots = Self.reverseLinkSlots(of: operations, attributes: preparedStore.attributes)
    // #932: entities the store does not show, so the context can name a pending write that deletes one.
    let absentEntityIDs = Set(
      slots.keys.filter { preparedStore.indexes.copiedAttributeSlots(entityID: $0)?.isEmpty ?? true }
    )
    // #1378: the frame's scalar facts in cardinality-one slots the store leaves empty, on entities it shows, so the
    // context can prove that no surviving write removes one. #1756: where a delete can cascade into the entity's
    // namespace, the context also proves that no surviving write on the entity deletes an entity whose delete reaches
    // it, which the full rebase's replay would cascade into the slot.
    let emptySlots = Self.emptyServerApplySlots(
      of: operations,
      absentEntityIDs: absentEntityIDs,
      attributes: preparedStore.attributes,
      indexes: preparedStore.indexes
    )
    // #1270: a link the server issued an id for is written under its forward identity, and the outbox keeps that name;
    // this frame names the slot by the id. Its writers are looked up under both.
    var writeKeyNames: [String: [String]] = [:]
    for attributeID in Set(slots.values.joined()) {
      let names = preparedStore.attributes.forwardWriteNames(of: attributeID)
      if names.count > 1 { writeKeyNames[attributeID] = names }
    }
    return .context(
      InstantServerApplyReductionContextRequest(
        slots: slots,
        writeKeyNames: writeKeyNames,
        reverseLinkSlots: reverseLinkSlots,
        absentEntityIDs: absentEntityIDs,
        emptySlots: emptySlots.slots,
        cascadeSources: emptySlots.cascadeSources
      )
    )
  }

  static func reducedServerApplyOperations(
    _ operations: [InstantTripleOperation],
    context: InstantServerApplyReductionContext,
    attributes: AttributeStore,
    indexes: TripleIndexes
  ) -> InstantServerApplyReduction {
    func holds(_ triple: InstantTriple) -> Bool {
      Self.visibleSlot(indexes, entityID: triple.entityID, attributeID: triple.attributeID)?[triple.value] != nil
    }
    func shownValue(of slot: InstantVisibleWriteKey) -> InstantValue? {
      guard case let .one(value, _)? = Self.visibleSlot(
        indexes,
        entityID: slot.entityID,
        attributeID: slot.attributeID
      ) else { return nil }
      return value
    }
    var kept: [InstantTripleOperation] = []
    var commuting: [InstantTripleOperation] = []
    var receiptPatches: [String: [InstantTriple]] = [:]
    for operation in operations {
      switch operation {
      case let .insert(triple):
        let factHolds = holds(triple)
        // #932: an entity a surviving write deletes last stays deleted whatever the server says of it; what the full
        // rebase would change is the base beneath the writes, in the first writer's receipt or, for a slot no surviving
        // write sets, in the deleting write's own receipt. Scribe's live line is deleted by its final while the server
        // still shows the row.
        if let deleterID = context.deletingWriterByEntity[triple.entityID] {
          switch Self.deletedEntityReceiptPatch(for: triple, deleterID: deleterID, context: context, attributes: attributes, indexes: indexes) {
          case .holds:
            continue
          case let .patch(mutationIDs):
            for mutationID in mutationIDs {
              receiptPatches[mutationID, default: []].append(triple)
            }
            continue
          case .declined:
            return .declined(.deletedEntityFact, fact: triple)
          }
        }
        guard context.shadowedEntityIDs.contains(triple.entityID) else {
          if factHolds { continue }
          if case let .ref(targetEntityID) = triple.value,
            context.shadowedEntityIDs.contains(targetEntityID)
          {
            return .declined(.linksToShadowedEntity, fact: triple)
          }
          kept.append(operation)
          continue
        }
        let slot = InstantVisibleWriteKey(entityID: triple.entityID, attributeID: triple.attributeID)
        // A pending write that inserts this link from the other side (an attachment's or a transcription's
        // `recording`, materialized as the recording's `attachments` or `transcriptions`) leaves no write key on this
        // slot. Its receipt, in the store's physical form, still shows whether the link was there beneath it.
        if let reverseSlot = Self.reverseLinkSlot(of: triple, attributes: attributes),
          let firstReverseWriterID = context.firstReverseLinkWriterBySlot[reverseSlot]
        {
          guard context.firstWriterBySlot[slot] == nil,
            factHolds,
            let firstReverseWriter = context.bodies[firstReverseWriterID],
            let lastReverseWriter = context.lastReverseLinkWriterBySlot[reverseSlot].flatMap({ context.bodies[$0] }),
            Self.insertedValue(of: reverseSlot, in: lastReverseWriter, attributes: attributes) == .ref(triple.entityID)
          else { return .declined(.reverseLinkWriter, fact: triple) }
          switch Self.linkBeforeImage(of: triple, in: firstReverseWriter) {
          case .present:
            continue
          case .absent:
            // The server added the link beneath the writer (its answer is in flight, or a replay was applied).
            receiptPatches[firstReverseWriterID, default: []].append(triple)
            continue
          case .entityCreated, .unknown:
            return .declined(.reverseLinkWriter, fact: triple)
          }
        }
        guard let firstWriterID = context.firstWriterBySlot[slot] else {
          // No surviving write inserts this slot, so the store's value here is the base's, and the server's fact
          // replaces it whatever the stamps (#431): the whole-component rebase applies it authoritatively
          // (`applyInsert` with `.preserveExactResident`). A resident fact a pruned local write left behind carries
          // this device's clock, later than the slot's `created_at` that every later server value of the slot keeps,
          // and last-write-wins kept it forever. The rebase runs once: the next frame's restatement holds.
          if factHolds { continue }
          // #1378: a slot the store leaves empty holds no such fact. When no surviving write on the entity deletes it
          // or retracts the slot, the full rebase leaves the server's fact as the slot's only value: the peel leaves
          // the slot empty and the replay does not touch it. "The next frame holds" fails here: a live recording's
          // list restates its newest segment's unset field as null on every new line, so every frame declined.
          guard context.unwrittenEmptySlots.contains(slot), Self.visibleSlot(
            indexes,
            entityID: triple.entityID,
            attributeID: triple.attributeID
          ) == nil else {
            return .declined(.changesShadowedFact, fact: triple)
          }
          commuting.append(operation)
          // A pending write that created the entity deletes it on rollback; with the server holding the entity, the
          // full rebase's replay of that write restores only the slots it writes, as its patched receipt does.
          if let firstOverlayID = context.firstOverlayByEntity[triple.entityID],
            let firstOverlay = context.bodies[firstOverlayID],
            Self.beforeImageState(of: slot, in: firstOverlay) == .entityCreated
          {
            receiptPatches[firstOverlayID, default: []].append(triple)
          }
          continue
        }
        // Every surviving writer replaces this cardinality-one slot, so what the store shows is the latest writer's
        // value whatever the base holds. The store must show it: a write that lost to a later-stamped resident fact
        // is invisible, and only the full rebase's replay would surface it. The first writer must replace the slot
        // too (a merge reads the base).
        guard attributes[triple.attributeID]?.cardinality == .one,
          let firstWriter = context.bodies[firstWriterID],
          Self.insertedValue(of: slot, in: firstWriter, attributes: attributes) != nil,
          let lastWriter = context.lastWriterBySlot[slot].flatMap({ context.bodies[$0] }),
          let lastWrittenValue = Self.insertedValue(of: slot, in: lastWriter, attributes: attributes),
          shownValue(of: slot) == lastWrittenValue
        else { return .declined(.shadowedSlotNotReplaced, fact: triple) }
        // The base value beneath the writers lives in one place: the first writer's before-image. When the server
        // changed it (a write whose answer is still in flight, a replay the server already applied, another device),
        // the full rebase would replay the writers over the new value and change only that receipt. Patch it instead.
        let firstOverlayCreatedEntity = context.firstOverlayByEntity[triple.entityID]
          .flatMap { context.bodies[$0] }
          .map { Self.beforeImageState(of: slot, in: $0) == .entityCreated } ?? false
        switch Self.beforeImageState(of: slot, in: firstWriter) {
        case let .present(fact) where fact.value == triple.value:
          continue
        case .present:
          // The server's fact replaces the base beneath the writers whatever the stamps, as the full rebase's
          // authoritative apply does (#431).
          receiptPatches[firstWriterID, default: []].append(triple)
        case .entityCreated:
          // The first writer created the entity, and the server now has it (the create's answer is in flight, or it
          // was a replay the server applied).
          receiptPatches[firstWriterID, default: []].append(triple)
        case .absent where context.firstOverlayByEntity[triple.entityID] == firstWriterID || firstOverlayCreatedEntity:
          // No earlier pending write touches the entity, or the earliest one created it: either way nothing beneath
          // the first writer removed a base value.
          receiptPatches[firstWriterID, default: []].append(triple)
        case .absent, .unknown:
          return .declined(.unprovenBeforeImage, fact: triple)
        }
        if firstOverlayCreatedEntity, let firstOverlayID = context.firstOverlayByEntity[triple.entityID],
          firstOverlayID != firstWriterID
        {
          // The server has the entity, so the create beneath this writer no longer deletes it on rollback.
          receiptPatches[firstOverlayID, default: []].append(triple)
        }

      case let .retract(triple):
        if context.shadowedEntityIDs.contains(triple.entityID) {
          return .declined(.retractsShadowedFact, fact: triple)
        }
        // Removing a free entity's link commutes with the pending writes on the linked entity unless a delete
        // cascades along the link: those writes insert, and none of them depends on another entity's link being
        // present. (A scrolled-away transcript segment leaves a paged result this way.)
        if case let .ref(targetEntityID) = triple.value,
          context.shadowedEntityIDs.contains(targetEntityID),
          attributes[triple.attributeID].map({ $0.onDelete != .none || $0.onDeleteReverse != .none }) ?? true
        {
          return .declined(.linksToShadowedEntity, fact: triple)
        }
        kept.append(operation)

      default:
        return .declined(.unsupportedOperation)
      }
    }
    return .reduced(kept, receiptPatches: receiptPatches, commuting: commuting)
  }

  /// The frame's scalar facts in cardinality-one slots the store leaves empty, by entity, on entities the store shows
  /// (#1378). ``reducedServerApplyOperations(_:context:attributes:indexes:)`` keeps such a fact without the full rebase
  /// once the context proves no surviving write removes it.
  ///
  /// #1756: a slot in a namespace a delete can cascade into is one too, with the namespaces whose deletes can reach it
  /// (`cascadeSources`), so the context can prove that no surviving write on its entity deletes one of them. #1378 left
  /// those namespaces out whole, and Scribe's recording cascades to its lines: on 2026-11-04 the iPad's Recording 364
  /// (12,000 writes queued) peeled and replayed about 7,600 writes for each frame that restated a new preview line's
  /// unset `retiredAtMs`, 80 times over 1 s, until no recording would load.
  static func emptyServerApplySlots(
    of operations: [InstantTripleOperation],
    absentEntityIDs: Set<String>,
    attributes: AttributeStore,
    indexes: TripleIndexes
  ) -> (slots: [String: Set<String>], cascadeSources: [String: Set<String>]) {
    var candidates: [InstantTriple] = []
    for operation in operations {
      guard case let .insert(triple) = operation, !absentEntityIDs.contains(triple.entityID) else { continue }
      switch triple.value {
      case .ref, .lookupRef:
        continue
      case .null, .string, .number, .bool, .date, .json:
        break
      }
      guard attributes[triple.attributeID]?.cardinality == .one,
        visibleSlot(indexes, entityID: triple.entityID, attributeID: triple.attributeID) == nil
      else { continue }
      candidates.append(triple)
    }
    guard !candidates.isEmpty else { return ([:], [:]) }
    var slots: [String: Set<String>] = [:]
    var cascadeSources: [String: Set<String>] = [:]
    var sourcesByNamespace: [String: Set<String>] = [:]
    for triple in candidates {
      guard let namespace = attributes[triple.attributeID]?.namespace else { continue }
      let sources: Set<String>
      if let known = sourcesByNamespace[namespace] {
        sources = known
      } else {
        sources = InstantServerApplyCascade.sources(into: namespace, attributes: attributes)
        sourcesByNamespace[namespace] = sources
      }
      slots[triple.entityID, default: []].insert(triple.attributeID)
      if !sources.isEmpty { cascadeSources[triple.entityID, default: []].formUnion(sources) }
    }
    return (slots, cascadeSources)
  }

  enum DeletedEntityReceiptPatch: Equatable {
    /// The receipts already hold the server's fact as the slot's base.
    case holds
    /// These writes' receipts take the server's fact as the slot's base.
    case patch([String])
    case declined
  }

  /// Where a server fact on an entity that `deleterID` deletes last lands in the full rebase (#932): the store keeps
  /// the entity deleted, and only the receipt holding the slot's base changes. That is the slot's first surviving
  /// writer, when one replaces the slot (the latest writer's value is what the deleting write's receipt restores), or
  /// the deleting write itself, whose receipt restores the entity as it stood beneath it.
  static func deletedEntityReceiptPatch(
    for triple: InstantTriple,
    deleterID: String,
    context: InstantServerApplyReductionContext,
    attributes: AttributeStore,
    indexes: TripleIndexes
  ) -> DeletedEntityReceiptPatch {
    guard attributes[triple.attributeID]?.cardinality == .one,
      reverseLinkSlot(of: triple, attributes: attributes) == nil
    else { return .declined }
    switch triple.value {
    case .ref, .lookupRef: return .declined
    case .null, .string, .number, .bool, .date, .json: break
    }
    // The store must show the entity deleted, as the deleting write left it.
    guard indexes.copiedAttributeSlots(entityID: triple.entityID)?.isEmpty ?? true,
      let deleter = context.bodies[deleterID]
    else { return .declined }
    let slot = InstantVisibleWriteKey(entityID: triple.entityID, attributeID: triple.attributeID)
    if let firstWriterID = context.firstWriterBySlot[slot] {
      // Every surviving writer replaces the slot, and the first one's receipt holds the base.
      // The deleting write's receipt must restore the latest writer's value, as the store must show it for a slot of an
      // entity the store shows: a write that lost to a later-stamped resident fact surfaces only in the full rebase.
      guard firstWriterID != deleterID,
        let firstWriter = context.bodies[firstWriterID],
        insertedValue(of: slot, in: firstWriter, attributes: attributes) != nil,
        let lastWriter = context.lastWriterBySlot[slot].flatMap({ context.bodies[$0] }),
        let lastWrittenValue = insertedValue(of: slot, in: lastWriter, attributes: attributes),
        case let .present(restored) = beforeImageState(of: slot, in: deleter),
        restored.value == lastWrittenValue
      else { return .declined }
      // As for a slot the store shows (`reducedServerApplyOperations`): an earliest overlay that created the entity
      // no longer deletes it on rollback once the server has it.
      let firstOverlayID = context.firstOverlayByEntity[triple.entityID]
      let firstOverlayCreatedEntity = firstOverlayID
        .flatMap { context.bodies[$0] }
        .map { beforeImageState(of: slot, in: $0) == .entityCreated } ?? false
      let createdBeneath = firstOverlayCreatedEntity && firstOverlayID != firstWriterID ? [firstOverlayID!] : []
      switch beforeImageState(of: slot, in: firstWriter) {
      case let .present(fact) where fact.value == triple.value:
        return .holds
      case .present, .entityCreated:
        return .patch([firstWriterID] + createdBeneath)
      case .absent where firstOverlayID == firstWriterID || firstOverlayCreatedEntity:
        return .patch([firstWriterID] + createdBeneath)
      case .absent, .unknown:
        return .declined
      }
    }
    // No surviving write sets the slot: its base is what the deleting write's receipt restores.
    switch beforeImageState(of: slot, in: deleter) {
    case let .present(fact) where fact.value == triple.value:
      return .holds
    case .present:
      return .patch([deleterID])
    case .absent where context.firstOverlayByEntity[triple.entityID] == deleterID:
      // Nothing beneath the deleting write touches the entity, so the slot was empty there.
      return .patch([deleterID])
    case .absent, .entityCreated, .unknown:
      return .declined
    }
  }

  /// The visible values of one slot, without materializing the entity's other facts: an entity can hold 20,000 links
  /// (`InstantEntityWriteScopeTests`).
  static func visibleSlot(_ indexes: TripleIndexes, entityID: String, attributeID: String) -> AttrSlot? {
    indexes.copiedAttributeSlots(entityID: entityID)?[attributeID]
  }

  /// The reverse-form slot a pending write would insert to create this link fact, when the attribute is a link: for
  /// `(recording, recordings/segments, segment)` it is `(segment, transcriptionSegments/recording)`.
  static func reverseLinkSlot(of triple: InstantTriple, attributes: AttributeStore) -> InstantVisibleWriteKey? {
    guard case let .ref(targetEntityID) = triple.value,
      let reverseIdentity = attributes[triple.attributeID]?.reverseIdentity,
      reverseIdentity != triple.attributeID
    else { return nil }
    return InstantVisibleWriteKey(entityID: targetEntityID, attributeID: reverseIdentity)
  }

  private static func reverseLinkSlots(
    of operations: [InstantTripleOperation],
    attributes: AttributeStore
  ) -> Set<InstantVisibleWriteKey> {
    var slots: Set<InstantVisibleWriteKey> = []
    for operation in operations {
      guard case let .insert(triple) = operation,
        let slot = reverseLinkSlot(of: triple, attributes: attributes)
      else { continue }
      slots.insert(slot)
    }
    return slots
  }

  /// What a cardinality-one slot held before `mutation` applied, from its durable rollback receipt.
  enum BeforeImage: Equatable {
    /// The receipt restores exactly this fact (value and stamp).
    case present(InstantTriple)
    /// The receipt restores no value: the slot was empty.
    case absent
    /// The receipt deletes the entity: this write created it, so the slot was empty.
    case entityCreated
    /// The receipt restores several values, or is not materialized.
    case unknown
  }

  static func beforeImageState(of slot: InstantVisibleWriteKey, in mutation: PendingMutation) -> BeforeImage {
    guard case let .materialized(rollback) = mutation.optimisticEffectReceipt else { return .unknown }
    var values: [InstantTriple] = []
    for operation in rollback.operations {
      switch operation {
      case let .insert(triple) where triple.entityID == slot.entityID && triple.attributeID == slot.attributeID:
        values.append(triple)
      case let .deleteEntity(entityID) where entityID == slot.entityID:
        return values.isEmpty ? .entityCreated : .unknown
      case let .deleteEntityInNamespace(entityID, _) where entityID == slot.entityID:
        return values.isEmpty ? .entityCreated : .unknown
      default:
        continue
      }
    }
    switch values.count {
    case 0: return .absent
    case 1: return .present(values[0])
    default: return .unknown
    }
  }

  /// Whether one link fact, in the store's physical (forward) form, was there before `mutation` applied: its receipt
  /// retracts the fact when the mutation added it. A receipt that restores the target under another entity, removes
  /// the fact, or deletes the linking entity is `.unknown`.
  static func linkBeforeImage(of fact: InstantTriple, in mutation: PendingMutation) -> BeforeImage {
    guard case let .materialized(rollback) = mutation.optimisticEffectReceipt else { return .unknown }
    var retracted = false
    var restored = false
    for operation in rollback.operations {
      switch operation {
      case let .retract(triple)
      where triple.entityID == fact.entityID && triple.attributeID == fact.attributeID && triple.value == fact.value:
        retracted = true
      case let .insert(triple) where triple.attributeID == fact.attributeID && triple.value == fact.value:
        // The same fact restored under its old stamp means the write only re-asserted it; under another entity it
        // means the write moved the target.
        guard triple.entityID == fact.entityID else { return .unknown }
        restored = true
      case let .deleteEntity(entityID) where entityID == fact.entityID:
        return .unknown
      case let .deleteEntityInNamespace(entityID, _) where entityID == fact.entityID:
        return .unknown
      default:
        continue
      }
    }
    return retracted && !restored ? .absent : .present(fact)
  }

  /// Removes refused writes without the whole-component rebase (#296). Each slot a refused write changed goes back to
  /// its before-image: in the next surviving writer's receipt when a later write replaces the slot, or in the store
  /// when none does. That is what the full rebase's replay without the refused write leaves. Nil (the full rebase runs)
  /// when two refused writes share a slot, a later write merges into one of its slots or re-asserts a link it added, or
  /// a later write touches an entity it created.
  static func failureSplice(
    context: InstantServerApplyReductionContext,
    attributes: AttributeStore
  ) -> InstantServerApplyFailureSplice? {
    var splice = InstantServerApplyFailureSplice()
    var splicedSlots: Set<InstantVisibleWriteKey> = []
    for failedID in context.failedOverlayIDs {
      guard let failed = context.bodies[failedID],
        case let .materialized(rollback) = failed.optimisticEffectReceipt
      else { return nil }
      if !(context.createdEntitiesTouchedAfterFailed[failedID] ?? []).isEmpty { return nil }
      let nextWriters = context.nextWriterAfterFailed[failedID] ?? [:]
      // The refused write's write keys, by the physical slot each lands on.
      var nextWriterBySlot: [InstantVisibleWriteKey: String] = [:]
      for (key, writerID) in nextWriters {
        guard let resolved = attributes.lookupAttribute(id: key.attributeID) else {
          nextWriterBySlot[key] = writerID
          continue
        }
        // A later write that re-asserts a link the refused write made from the other side: the full rebase decides.
        guard resolved.direction == .forward else { return nil }
        nextWriterBySlot[InstantVisibleWriteKey(entityID: key.entityID, attributeID: resolved.attribute.id)] = writerID
      }
      var operationsBySlot: [InstantVisibleWriteKey: [InstantTripleOperation]] = [:]
      var slotOrder: [InstantVisibleWriteKey] = []
      for operation in rollback.operations {
        switch operation {
        case let .insert(triple), let .retract(triple):
          let slot = InstantVisibleWriteKey(entityID: triple.entityID, attributeID: triple.attributeID)
          if operationsBySlot[slot] == nil { slotOrder.append(slot) }
          operationsBySlot[slot, default: []].append(operation)
        case .deleteEntity, .deleteEntityInNamespace:
          // It created the entity and nothing after it touches the entity: delete it.
          splice.storeOperations.append(operation)
        default:
          return nil
        }
      }
      for slot in slotOrder {
        guard splicedSlots.insert(slot).inserted else { return nil }
        let slotOperations = operationsBySlot[slot] ?? []
        guard let nextWriterID = nextWriterBySlot[slot] else {
          // No surviving write replaces the slot: the store goes back to the refused write's before-image.
          splice.storeOperations.append(contentsOf: restoredAsBase(slotOperations))
          continue
        }
        guard attributes[slot.attributeID]?.cardinality == .one,
          let nextWriter = context.bodies[nextWriterID],
          insertedValue(of: slot, in: nextWriter, attributes: attributes) != nil
        else { return nil }
        let beforeImage: [InstantTriple] = slotOperations.compactMap { operation in
          if case let .insert(triple) = operation { return triple }
          return nil
        }
        guard beforeImage.count <= 1 else { return nil }
        var rebase = splice.receiptRebases[nextWriterID] ?? InstantServerApplyFailureSplice.ReceiptRebase()
        if let fact = beforeImage.first {
          rebase.baseFacts.append(restoredAsBase(fact))
        } else {
          rebase.absentSlots.insert(slot)
        }
        splice.receiptRebases[nextWriterID] = rebase
      }
      splice.removedFailedIDs.insert(failedID)
    }
    return splice
  }

  /// A refused write's restored facts, stamped so that any server fact wins against them under last-write-wins (#296).
  ///
  /// Removing a refused write restores what lay beneath it: base facts, or the values of an earlier pending write,
  /// which still shows through its own receipt. Upstream shows the server's results with the remaining pending writes
  /// on top, and a refused write leaves nothing behind, so the server's facts must win against what it restores. The
  /// restored facts can carry this device's stamps, and Instant stamps a cardinality-one fact with the time its slot
  /// was first set (an update keeps `created_at`), so a device stamp usually wins. The differential test's seed 15
  /// showed a final segment as not final after a refused replay, whether the splice or the whole-component rebase
  /// removed the write.
  static func restoredAsBase(_ rollback: InstantStoreTransaction) -> InstantStoreTransaction {
    InstantStoreTransaction(id: rollback.id, operations: restoredAsBase(rollback.operations))
  }

  /// The receipt's operations as written, then each fact it restored again at txTime 0. The receipt itself decides
  /// what comes back (it retracts the overlay's value before restoring the before-image); only the restored facts'
  /// stamps change, so a receipt that relies on its own stamp to replace the overlay's value still does.
  static func restoredAsBase(_ operations: [InstantTripleOperation]) -> [InstantTripleOperation] {
    var restored = operations
    for operation in operations {
      guard case let .insert(triple) = operation else { continue }
      restored.append(.retract(triple))
      restored.append(.insert(restoredAsBase(triple)))
    }
    return restored
  }

  static func restoredAsBase(_ triple: InstantTriple) -> InstantTriple {
    var triple = triple
    triple.txTime = InstantTimestamp(milliseconds: 0)
    return triple
  }

  /// The rollback receipt `mutation` would carry had it been prepared over `baseFacts` (#296), the receipt a
  /// whole-component rebase computes when it replays the mutation over a base that holds those facts:
  /// - On each slot of an existing entity that the mutation writes, the receipt retracts the written value and restores
  ///   the base fact. Other slots keep their operations.
  /// - When the receipt deletes an entity the mutation created and the base now holds it, the delete becomes a
  ///   retraction of each written fact on that entity, restoring the base fact where the base holds the slot.
  /// Base facts on slots the mutation does not write only prove that their entity exists. Nil when the receipt is not
  /// materialized.
  static func rollbackTransaction(
    of mutation: PendingMutation,
    rebasedOnto baseFacts: [InstantTriple],
    absentSlots: Set<InstantVisibleWriteKey> = [],
    attributes: AttributeStore
  ) -> InstantStoreTransaction? {
    guard case let .materialized(rollback) = mutation.optimisticEffectReceipt else { return nil }
    // What the mutation's overlay shows, in the store's physical form: the last value per cardinality-one slot, and
    // every value of a many-valued one.
    var written: [InstantVisibleWriteKey: [InstantTriple]] = [:]
    var writtenOrder: [InstantVisibleWriteKey] = []
    for operation in mutation.transaction.operations {
      guard case let .insert(logical) = operation else { continue }
      var triple = logical
      if let resolved = attributes.lookupAttribute(id: logical.attributeID) {
        if resolved.direction == .reverse {
          guard case let .ref(forwardEntityID) = logical.value else { return nil }
          triple.entityID = forwardEntityID
          triple.attributeID = resolved.attribute.id
          triple.value = .ref(logical.entityID)
        } else {
          triple.attributeID = resolved.attribute.id
        }
      }
      let slot = InstantVisibleWriteKey(entityID: triple.entityID, attributeID: triple.attributeID)
      if written[slot] == nil { writtenOrder.append(slot) }
      if attributes[triple.attributeID]?.cardinality == .many {
        written[slot, default: []].removeAll { $0.value == triple.value }
        written[slot, default: []].append(triple)
      } else {
        written[slot] = [triple]
      }
    }
    var baseBySlot: [InstantVisibleWriteKey: [InstantTriple]] = [:]
    // A slot that is empty beneath the write (a refused write beneath it set it, and is removed).
    for slot in absentSlots { baseBySlot[slot] = [] }
    for fact in baseFacts {
      baseBySlot[InstantVisibleWriteKey(entityID: fact.entityID, attributeID: fact.attributeID), default: []].append(fact)
    }
    func rebased(
      _ slot: InstantVisibleWriteKey,
      existing: [InstantTripleOperation],
      isCreated: Bool
    ) -> [InstantTripleOperation] {
      let writtenTriples = written[slot] ?? []
      let base = baseBySlot[slot] ?? []
      if attributes[slot.attributeID]?.cardinality == .many {
        let baseValues = Set(base.map(\.value))
        guard !isCreated else {
          return writtenTriples.filter { !baseValues.contains($0.value) }.map(InstantTripleOperation.retract)
        }
        // A many-valued slot keeps every other value's operation: the base now holds these values, so the receipt
        // no longer removes them.
        return existing.filter { operation in
          if case let .retract(triple) = operation { return !baseValues.contains(triple.value) }
          return true
        }
      }
      guard let shown = writtenTriples.last else { return [] }
      let retraction = existing.first { operation in
        if case let .retract(triple) = operation { return triple.value == shown.value }
        return false
      } ?? .retract(shown)
      return [retraction] + base.prefix(1).map(InstantTripleOperation.insert)
    }
    func isOn(_ slot: InstantVisibleWriteKey, _ operation: InstantTripleOperation) -> Bool {
      switch operation {
      case let .insert(triple), let .retract(triple):
        triple.entityID == slot.entityID && triple.attributeID == slot.attributeID
      default:
        false
      }
    }
    var operations = rollback.operations
    let baseEntities = Set(baseFacts.map(\.entityID))
    var createdEntities: Set<String> = []
    for entityID in baseEntities.sorted() {
      guard let index = operations.firstIndex(where: { operation in
        switch operation {
        case let .deleteEntity(deleted): deleted == entityID
        case let .deleteEntityInNamespace(deleted, _): deleted == entityID
        default: false
        }
      }) else { continue }
      createdEntities.insert(entityID)
      operations.removeAll { operation in
        switch operation {
        case let .deleteEntity(deleted): deleted == entityID
        case let .deleteEntityInNamespace(deleted, _): deleted == entityID
        default: false
        }
      }
      let replacement = writtenOrder.filter { $0.entityID == entityID }.flatMap {
        rebased($0, existing: [], isCreated: true)
      }
      operations.insert(contentsOf: replacement, at: min(index, operations.endIndex))
    }
    // #932: a slot of an entity this write deletes and does not set: its receipt restores the entity as it stood, so
    // the server's fact replaces what the receipt restores there.
    for slot in baseBySlot.keys.sorted(by: { ($0.entityID, $0.attributeID) < ($1.entityID, $1.attributeID) })
    where written[slot] == nil && !createdEntities.contains(slot.entityID)
      && InstantServerApplyDeletion.deletesLast(slot.entityID, in: mutation.transaction.operations)
    {
      let position = operations.firstIndex { isOn(slot, $0) } ?? operations.endIndex
      operations.removeAll { isOn(slot, $0) }
      operations.insert(
        contentsOf: (baseBySlot[slot] ?? []).prefix(1).map(InstantTripleOperation.insert),
        at: min(position, operations.endIndex)
      )
    }
    for slot in baseBySlot.keys.sorted(by: { ($0.entityID, $0.attributeID) < ($1.entityID, $1.attributeID) })
    where !createdEntities.contains(slot.entityID) && written[slot] != nil {
      let existing = operations.filter { isOn(slot, $0) }
      let position = operations.firstIndex { isOn(slot, $0) } ?? operations.endIndex
      // `position` is the slot's first operation, so removing the slot's operations leaves it in place.
      operations.removeAll { isOn(slot, $0) }
      operations.insert(
        contentsOf: rebased(slot, existing: existing, isCreated: false),
        at: min(position, operations.endIndex)
      )
    }
    return InstantStoreTransaction(id: rollback.id, operations: operations)
  }

  /// The value `mutation` last inserts into a slot, under any name a write gives the slot's attribute; nil when it
  /// merges into the slot instead or never writes it.
  ///
  /// #1270: a link the server issued an id for is written under its forward identity and held, in the store and in
  /// every server frame, under the id. Read under the id alone, a device's preview-link writes inserted nothing.
  private static func insertedValue(
    of slot: InstantVisibleWriteKey,
    in mutation: PendingMutation,
    attributes: AttributeStore
  ) -> InstantValue? {
    let names = attributes.forwardWriteNames(of: slot.attributeID)
    var value: InstantValue?
    for operation in mutation.transaction.operations {
      switch operation {
      case let .insert(triple) where triple.entityID == slot.entityID && names.contains(triple.attributeID):
        value = triple.value
      case let .merge(triple) where triple.entityID == slot.entityID && names.contains(triple.attributeID):
        return nil
      default:
        continue
      }
    }
    return value
  }

  /// The level of a server apply's gate-held event: `warning` from 1 s, `notice` from 250 ms, `debug` below (#277).
  ///
  /// #932 (2026-10-23): 250-999 ms was `info`, which a host's diagnostics bridge counts per minute without the fields;
  /// once the phone's holds fell under 1 s they arrived as counts only. A hold that long stalls every read and write
  /// behind it, so it is a notice, and each arrives with its commit's parts.
  static func serverApplyGateHeldLevel(heldMilliseconds: Int) -> InstantDiagnosticLevel {
    heldMilliseconds >= 1_000 ? .warning : heldMilliseconds >= 250 ? .notice : .debug
  }

  /// One record per server apply: how long it held the operation gate, split by part. Local
  /// writes queue behind every millisecond of it, so an apply past 250 ms is reported at `notice`
  /// and past 1 s at `warning` (#277, #932).
  ///
  /// #932: it also names the path (`reduced`, or why the apply peeled and replayed its whole component), the attempt,
  /// how many writes the plan peeled and replayed, and where the commit spent its time inside the persistence actor.
  /// The commit phase minus `commitInsideMilliseconds` is the wait for that actor.
  private func recordServerApplyGateTimeline(
    _ timeline: InstantServerApplyGateTimeline,
    endedAt: ContinuousClock.Instant,
    processedTransactionID: String,
    pendingMutationCount: Int,
    catchUpReplayCount: Int,
    catchUpBodyCount: Int,
    changedEntityCount: Int,
    path: String,
    declinedAttributeID: String? = nil,
    attempt: Int,
    heldFromSeed: Bool,
    planningHeldMilliseconds: Int,
    staleStages: [InstantServerApplyStaleStage] = [],
    plan: InstantServerApplyPlan,
    commitTiming: InstantServerApplyCommitTiming
  ) async {
    // #1011: each committed apply's path, counted, so a host's energy ledger says how often the reduction declined and why
    // (the decline's own event is debug-level).
    InstantEnergyMeter.recordServerApply(path: path)
    let heldMilliseconds = InstantServerApplyGateTimeline.milliseconds(
      from: timeline.enteredAt,
      to: endedAt
    )
    let phases = timeline.phaseMilliseconds(endedAt: endedAt)
    let waiterCount = await operationGate.waiterCount
    var metadata: [String: String] = [
      "heldMilliseconds": String(heldMilliseconds),
      "waiterCount": String(waiterCount),
      "pendingMutationCount": String(pendingMutationCount),
      "catchUpReplayCount": String(catchUpReplayCount),
      "catchUpBodyCount": String(catchUpBodyCount),
      "changedEntityCount": String(changedEntityCount),
      "path": path,
      "attempt": String(attempt),
      "heldFromSeed": String(heldFromSeed),
      "planningHeldMilliseconds": String(planningHeldMilliseconds),
      "plannedBodyCount": String(plan.plannedBodyCount),
      "plannedComponentBodyCount": String(plan.plannedComponentBodyCount),
      "commitInsideMilliseconds": String(commitTiming.insideMilliseconds),
      "commitValidateMilliseconds": String(commitTiming.validateMilliseconds),
      "commitFactsMilliseconds": String(commitTiming.factsMilliseconds),
      "commitOutboxMilliseconds": String(commitTiming.outboxMilliseconds),
      "commitResultsMilliseconds": String(commitTiming.resultsMilliseconds),
      "commitBookkeepingMilliseconds": String(commitTiming.bookkeepingMilliseconds),
      "commitSQLiteCommitMilliseconds": String(commitTiming.sqliteCommitMilliseconds),
      "commitResultJSONBytes": String(commitTiming.resultJSONBytes),
      "commitDeletedOutboxRowCount": String(commitTiming.deletedOutboxRowCount),
    ]
    for phase in phases {
      metadata["\(phase.name)Milliseconds"] = String(phase.milliseconds)
    }
    if let declinedAttributeID { metadata["declinedAttributeID"] = declinedAttributeID }
    // #1494: where each earlier attempt went stale, in order.
    if !staleStages.isEmpty { metadata["staleStages"] = staleStages.map(\.rawValue).joined(separator: ",") }
    let declinedOn = declinedAttributeID.map { " on \($0)" } ?? ""
    let summary = phases.map { "\($0.name) \($0.milliseconds) ms" }.joined(separator: ", ")
    let commitSummary = [
      ("validate", commitTiming.validateMilliseconds),
      ("facts", commitTiming.factsMilliseconds),
      ("outbox", commitTiming.outboxMilliseconds),
      ("results", commitTiming.resultsMilliseconds),
      ("bookkeeping", commitTiming.bookkeepingMilliseconds),
      ("SQLite commit", commitTiming.sqliteCommitMilliseconds),
    ].map { "\($0.0) \($0.1) ms" }.joined(separator: ", ")
    InstantDiagnostics.shared.record(
      Self.serverApplyGateHeldLevel(heldMilliseconds: heldMilliseconds),
      subsystem: "instant-swift-data-core",
      category: "concurrency",
      event: "server-apply.operation-gate-held",
      message: """
        Server apply held the operation gate \(heldMilliseconds) ms with \(pendingMutationCount) \
        pending mutations (\(summary)); \(waiterCount) caller(s) queued behind it. \(path)\(declinedOn), attempt \(attempt), \
        \(plan.plannedComponentBodyCount) writes peeled and replayed; commit inside the store \
        \(commitTiming.insideMilliseconds) ms (\(commitSummary)).
        """,
      metadata: metadata,
      correlationID: processedTransactionID
    )
  }

  /// `prepared` with what `transactions` need from SQLite beside memory before they are applied to it: the deferred
  /// values they can touch, and every fact this device keeps of each entity they name that neither `prepared` nor memory
  /// holds a fact of (#1165).
  private func hydrateDeferredValuesForServerApply(
    _ transactions: [InstantStoreTransaction],
    over prepared: PreparedStoreMutation,
    planID: String
  ) async throws -> PreparedStoreMutation {
    guard !transactions.isEmpty else { return prepared }
    let policy = configuration.deferredValueResidency
    var namedEntityIDs: Set<String> = []
    for transaction in transactions {
      namedEntityIDs.formUnion(policy.directEntityIDs(in: transaction))
    }
    // #1165: a result that selects some fields of an entity memory lacks restated those fields as a new entity, and the
    // commit's save deleted the entity's other rows. Memory decides with the apply's own store: an entity a pending write
    // created is absent from the store once its overlay is peeled, and its rows on disk are that write's, not the
    // server's. Only an entity absent from both asks the store, so a peel or replay of resident writes costs no turn.
    var keptOnDiskEntityIDs = namedEntityIDs.filter {
      !prepared.indexes.containsEntity($0, namespace: nil, attributes: prepared.attributes)
    }
    if !keptOnDiskEntityIDs.isEmpty {
      recordActorHop(.store)
      keptOnDiskEntityIDs = await store.entityIDsWithoutFacts(among: keptOnDiskEntityIDs)
    }
    var entityIDs: Set<String> = []
    if policy.isEnabled {
      entityIDs = namedEntityIDs
      for transaction in transactions {
        for operation in transaction.operations {
          for lookup in Self.serverApplyLookupRefs(in: operation) {
            guard let lookupAttribute = prepared.attributes.lookupAttribute(id: lookup.attributeID)
            else { continue }
            entityIDs.formUnion(
              prepared.indexes.entityIDs(
                matching: lookup,
                lookupAttribute: lookupAttribute
              )
            )
          }
        }
        if policy.requiresEntityDiscovery(in: transaction) {
          let preview = try await store.prepare(transaction, applyingTo: prepared)
          entityIDs.formUnion(preview.result.changedEntityIDs)
        }
      }
    }
    guard !entityIDs.isEmpty || !keptOnDiskEntityIDs.isEmpty else { return prepared }
    recordActorHop(.persistence)
    let besideMemory = try await persistence.loadFactsBesideMemory(
      deferredAttributeIDs: policy.attributeIDs,
      deferredEntityIDs: entityIDs,
      keptOnDiskEntityIDs: keptOnDiskEntityIDs
    )
    var hydrated = prepared
    // The facts kept on disk stay when the apply is installed, as a local write's do.
    hydrated.indexes.loadFactsKeptOnDisk(besideMemory.keptOnDisk, attributes: hydrated.attributes)
    guard !besideMemory.deferredValues.isEmpty else { return hydrated }
    recordActorHop(.store)
    return try await store.prepare(
      InstantStoreTransaction(
        id: "\(planID)-deferred-hydration",
        operations: besideMemory.deferredValues.map(InstantTripleOperation.insert)
      ),
      applyingTo: hydrated
    )
  }

  private static func serverApplyLookupRefs(
    in operation: InstantTripleOperation
  ) -> [InstantLookupRef] {
    switch operation {
    case let .mergeByLookup(entity, _, value, _, _),
      let .insertByLookup(entity, _, value, _, _),
      let .retractByLookup(entity, _, value, _, _):
      var lookups = [entity]
      if case let .lookupRef(valueLookup) = value { lookups.append(valueLookup) }
      return lookups
    case let .deleteEntityByLookup(entity),
      let .requireEntityMissingByLookup(entity, _),
      let .requireEntityExistsByLookup(entity, _),
      let .ruleParamsByLookup(entity, _, _):
      return [entity]
    case let .merge(triple), let .insert(triple), let .retract(triple):
      if case let .lookupRef(lookup) = triple.value { return [lookup] }
      return []
    case let .requireTripleExists(_, _, value):
      if case let .lookupRef(lookup) = value { return [lookup] }
      return []
    case .requireEntityMissing, .requireEntityExists,
      .deleteEntity, .deleteEntityInNamespace, .ruleParams:
      return []
    }
  }

  private var serverAttributesCacheMetadataKey: String {
    "live-server-attrs-cache:\(configuration.appID)|\(configuration.websocketURI.absoluteString)"
  }

  private func loadCachedServerAttributes() async -> InstantRuntimeLiveSession.CachedServerAttributes? {
    guard let raw = try? await persistence.loadMetadataValue(key: serverAttributesCacheMetadataKey),
      let data = raw.data(using: .utf8)
    else {
      return nil
    }
    return try? JSONDecoder().decode(InstantRuntimeLiveSession.CachedServerAttributes.self, from: data)
  }

  private func saveCachedServerAttributes(_ entry: InstantRuntimeLiveSession.CachedServerAttributes) async {
    guard let data = try? JSONEncoder().encode(entry),
      let raw = String(data: data, encoding: .utf8)
    else {
      return
    }
    try? await persistence.saveMetadataValue(
      raw,
      key: serverAttributesCacheMetadataKey,
      updatedAt: configuration.now()
    )
  }

  package func currentLiveServerAttributesForTesting() async -> [InstantLiveJSONValue] {
    await liveSession.currentServerAttributes()
  }

  @discardableResult
  @concurrent
  public func applyLiveRefresh(
    _ refreshOK: InstantLiveRefreshOK,
    receivedAt: InstantTimestamp? = nil
  ) async throws -> InstantLiveRefreshApplicationResult {
    let receivedAt = receivedAt ?? configuration.now()
    try await serverApplyGate.enterUnlessCancelled(operation: #function)
    do {
      try Task.checkCancellation()
      let seed = try await loadServerApplySeed(operationGateAlreadyHeld: false)
      let state = seed.state
      let attributeContext = try liveRefreshAttributeContexts.context(
        serverAttributes: refreshOK.attrs,
        existingAttributes: state.snapshot.store.attributes,
        localAttributeRevision: state.attributeRevision
      )
      let translated = try InstantLiveRefreshTranslator.translate(
        refreshOK,
        existingAttributes: state.snapshot.store.attributes,
        receivedAt: receivedAt,
        attributeContext: attributeContext
      )
      let applied = try await performApplyServerTransaction(
        translated.transaction,
        processedTransactionID: translated.processedTransactionID,
        receivedAt: receivedAt,
        confirmingMutationID: translated.confirmationMutationID,
        mergingAttributes: translated.attributesToMerge,
        liveQueryResultReplacements: translated.queryResultReplacements,
        // #1109: the translation limited each result's nested includes with the seed's attributes when the frame merges
        // none, so a save at the seed's attribute revision takes them as they are.
        liveQueryResultsLimitedAtAttributeRevision: translated.attributesToMerge.isEmpty
          ? seed.state.attributeRevision : nil,
        initialSeed: seed
      )
      await liveQueryResultState.record(translated.queryResultReplacements)
      let isPruneDue = !translated.queryResultReplacements.isEmpty
        && liveQueryResultPruningCadence.shouldPrune(
          afterSuccessfulWriteWithInterval: configuration.liveQueryResultPruningWriteInterval
        )

      await serverApplyGate.leave()
      // #1129: the prune runs in a task of its own, after the frame applier let go of this frame. It ran here, holding
      // the server-apply gate, and every frame behind it waited for the whole prune: in #1074's `prune-inline` exercise
      // the refresh queued behind applied after 1,815 ms against 45 ms for the one before it.
      if isPruneDue { requestCadencePrune() }
      // #1145: a frame that restates results may leave entities no result owns; it counts toward the next sweep.
      if !translated.queryResultReplacements.isEmpty,
        residencySweep.recordWrite(changing: [], interval: configuration.residencySweepWriteInterval)
      {
        requestResidencySweep()
      }
      return InstantLiveRefreshApplicationResult(
        transaction: applied.transaction,
        application: applied.application,
        confirmedMutation: applied.confirmedMutation,
        insertedTripleCount: translated.transaction.operations.count,
        mergedAttributeCount: applied.mergedAttributeCount
      )
    } catch {
      await serverApplyGate.leave()
      throw error
    }
  }

  @discardableResult
  @concurrent
  public func confirmMutationIfPresent(id: String) async throws -> PendingMutation? {
    await enterOperationGate()
    do {
      let result = try await performConfirmMutationIfPresent(id: id)
      await leaveOperationGate()
      InstantDiagnostics.shared.record(
        result.mutation == nil ? .debug : .notice,
        subsystem: "instant-swift-data-core",
        category: "mutation",
        event: result.mutation == nil
          ? "transaction.confirmation-not-found"
          : "transaction.local-confirmed",
        message: result.mutation == nil
          ? "A caller's local confirmation did not match an outbox mutation."
          : "A caller locally confirmed an outbox mutation without server-acceptance proof.",
        metadata: ["pendingMutationCount": String(result.pendingMutationCount)],
        correlationID: id
      )
      return result.mutation
    } catch {
      await leaveOperationGate()
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "mutation",
        event: "transaction.confirmation-failed",
        message: "Failed to apply a local outbox confirmation.",
        correlationID: id
      )
      throw error
    }
  }

  @concurrent
  package func acceptMutationIfPresent(
    id: String,
    serverTransactionID: String,
    claimToken: String?
  ) async throws -> PendingMutation? {
    await enterOperationGate(writes: [])
    do {
      let result = try await performAcceptMutationIfPresent(
        id: id,
        serverTransactionID: serverTransactionID,
        claimantID: automaticDeliveryClaimantID,
        claimToken: claimToken
      )
      await scheduleLiveMutationDeadlineWake(
        at: result.nextClaimDeadlineMilliseconds
      )
      await leaveOperationGate()
      let diagnosticLevel: InstantDiagnosticLevel
      let diagnosticEvent: String
      let diagnosticMessage: String
      if result.mutation == nil {
        diagnosticLevel = .debug
        diagnosticEvent = "transaction.acceptance-not-found"
        diagnosticMessage = "Server acceptance did not match a local outbox mutation."
      } else if result.didChange {
        diagnosticLevel = .notice
        diagnosticEvent = "transaction.server-accepted"
        diagnosticMessage = "Instant accepted an outbox mutation and retained its optimistic overlay until the server watermark catches up."
      } else {
        diagnosticLevel = .debug
        diagnosticEvent = "transaction.acceptance-already-recorded"
        diagnosticMessage = "Instant ignored a duplicate server acceptance after the first server transaction proof was recorded."
      }
      InstantDiagnostics.shared.record(
        diagnosticLevel,
        subsystem: "instant-swift-data-core",
        category: "mutation",
        event: diagnosticEvent,
        message: diagnosticMessage,
        metadata: [
          "recordedServerTransactionID": result.mutation?.serverTransactionID ?? "none",
          "pendingMutationCount": String(result.pendingMutationCount),
          "receivedServerTransactionID": serverTransactionID,
        ],
        correlationID: id
      )
      return result.mutation
    } catch {
      await leaveOperationGate()
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "mutation",
        event: "transaction.acceptance-failed",
        message: "Failed to retain an accepted Instant mutation until its server watermark.",
        correlationID: id
      )
      throw error
    }
  }

  private func performAcceptMutationIfPresent(
    id: String,
    serverTransactionID: String,
    claimantID: String,
    claimToken: String?
  ) async throws -> (
    mutation: PendingMutation?,
    pendingMutationCount: Int,
    didChange: Bool,
    nextClaimDeadlineMilliseconds: Int64?
  ) {
    for _ in 0..<5 {
      recordActorHop(.persistence)
      let outboxRevision = try await persistence.currentOutboxRevision()
      guard let acceptance = try await persistence.acceptOutboxMutation(
        id: id,
        serverTransactionID: serverTransactionID,
        claimantID: claimantID,
        claimToken: claimToken,
        expectedOutboxRevision: outboxRevision
      ) else { continue }
      guard let mutation = acceptance.mutation else {
        recordActorHop(.outbox)
        await outbox.remove(id: id)
        return (
          mutation: nil,
          pendingMutationCount: acceptance.pendingMutationCount,
          didChange: false,
          nextClaimDeadlineMilliseconds: acceptance.nextClaimDeadlineMilliseconds
        )
      }
      if acceptance.didChange {
        _ = try? await publishConnectionStatusWithGateHeld(
          pendingMutationCount: acceptance.pendingMutationCount
        )
        await publishMutationLifecycle(mutation)
      }
      recordActorHop(.outbox)
      await outbox.remove(id: mutation.id)
      return (
        mutation: mutation,
        pendingMutationCount: acceptance.pendingMutationCount,
        didChange: acceptance.didChange,
        nextClaimDeadlineMilliseconds: acceptance.nextClaimDeadlineMilliseconds
      )
    }

    throw outboxChangedDuringStatusUpdate(id: id)
  }

  private func performConfirmMutationIfPresent(
    id: String
  ) async throws -> (mutation: PendingMutation?, pendingMutationCount: Int) {
    for _ in 0..<5 {
      recordActorHop(.persistence)
      let outboxRevision = try await persistence.currentOutboxRevision()
      guard let confirmation = try await persistence.confirmOutboxMutationIfPresent(
        id: id,
        expectedOutboxRevision: outboxRevision
      ) else { continue }
      guard let mutation = confirmation.mutation else {
        await outbox.remove(id: id)
        return (nil, confirmation.pendingMutationCount)
      }
      recordActorHop(.outbox)
      await outbox.remove(id: mutation.id)
      _ = try? await publishConnectionStatusWithGateHeld(
        pendingMutationCount: confirmation.pendingMutationCount
      )
      await publishMutationLifecycle(mutation)
      return (mutation, confirmation.pendingMutationCount)
    }

    throw outboxChangedDuringStatusUpdate(id: id)
  }

  private func mergeLiveRefreshAttributes(
    _ attributes: [InstantAttribute],
    into snapshot: inout InstantStoreSnapshot
  ) -> Int {
    guard !attributes.isEmpty else { return 0 }
    let previousAttributes = Dictionary(
      uniqueKeysWithValues: snapshot.attributes.map { ($0.id, $0) }
    )
    var attributeStore = AttributeStore(attributes: snapshot.attributes)
    attributeStore.merge(attributes)
    snapshot.attributes = attributeStore.attributes
    return snapshot.attributes.filter { previousAttributes[$0.id] != $0 }.count
  }

  /// The attributes this device holds durably, as opposed to the ones a live session happens to
  /// be holding in memory.
  @concurrent
  package func persistedStoreAttributes() async throws -> [InstantAttribute] {
    await enterOperationGate()
    do {
      recordActorHop(.persistence)
      let attributes = try await loadCompactStateSynchronizingStore().snapshot.store.attributes
      await leaveOperationGate()
      return attributes
    } catch {
      await leaveOperationGate()
      throw error
    }
  }

  /// Writes the server's attribute set into the local cache.
  ///
  /// Instant models attributes as data: a device can only materialize namespaces it holds
  /// attributes for, and query observation refuses to subscribe to a namespace it cannot
  /// validate. A device that keeps the server's attribute set in memory only therefore goes
  /// permanently blind to every namespace added to the schema after its last sync — it never
  /// subscribes, so it never receives the payload that would have taught it the namespace.
  ///
  /// Upstream applies the set on every `init-ok`
  /// (`upstream/instant/client/packages/core/src/Reactor.js` line 640, `this._setAttrs(msg.attrs)`).
  /// Upstream replaces its whole in-memory attr store there and keeps locally minted attributes
  /// separately in `optimisticAttrs()`; this client persists a single attribute set, so it
  /// merges instead — a namespace/name pair the device already holds keeps its local attribute
  /// id, because local triples and pending mutations reference that id.
  ///
  /// The caller must already hold the operation gate.
  @discardableResult
  private func applyServerAttributesWithGateHeld(
    _ serverAttributes: [InstantLiveJSONValue]
  ) async throws -> Int {
    guard !serverAttributes.isEmpty else { return 0 }
    for _ in 0..<5 {
      recordActorHop(.persistence)
      let state = try await loadCompactStateSynchronizingStore()
      let attributesToMerge = try InstantLiveRefreshTranslator.attributesToMerge(
        serverAttributes: serverAttributes,
        existingAttributes: state.snapshot.store.attributes
      )
      guard !attributesToMerge.isEmpty else { return 0 }
      var storeSnapshot = await authoritativeStoreSnapshot(from: state)
      let previousStoreSnapshot = storeSnapshot
      let mergedCount = mergeLiveRefreshAttributes(attributesToMerge, into: &storeSnapshot)
      guard mergedCount > 0 else { return 0 }
      recordActorHop(.persistence)
      let didSave = try await persistence.saveRuntimePreparedStoreSnapshot(
        storeSnapshot,
        replacing: previousStoreSnapshot,
        expectedStoreRevision: state.storeRevision,
        expectedOutboxRevision: state.outboxRevision,
        expectedAttributeRevision: state.attributeRevision
      )
      if didSave {
        // Merge into the live store rather than replacing its snapshot: the persisted triples
        // are the ones this loop read, and the in-memory store may already carry newer
        // optimistic ones.
        recordActorHop(.store)
        _ = await store.mergeAttributesIfChanged(attributesToMerge)
        installedStoreRevisions.install(
          storeRevision: state.storeRevision,
          attributeRevision: state.attributeRevision + 1
        )
        InstantDiagnostics.shared.record(
          .notice,
          subsystem: "instant-swift-data-core",
          category: "connection",
          event: "connection.server-attributes-applied",
          message: "Stored attributes the server sent for namespaces this device did not have.",
          metadata: [
            "appID": configuration.appID,
            "mergedAttributeCount": String(mergedCount),
            "serverAttributeCount": String(serverAttributes.count),
            "namespaces": Set(attributesToMerge.map(\.namespace)).sorted()
              .joined(separator: ","),
          ]
        )
        return mergedCount
      }
      recordActorHop(.persistence)
      _ = try await loadCompactStateSynchronizingStore()
    }
    throw InstantError(
      code: .persistenceFailed,
      operation: "apply server attributes",
      message: "The local Instant cache changed repeatedly while storing the server's attributes.",
      recovery: "Retry the connection after other writers finish updating the shared cache."
    )
  }

  @discardableResult
  @concurrent
  package func rewriteResidentPersistenceSnapshotForTesting(
    name: String,
    transform: @Sendable (InstantPersistenceSnapshot) throws -> InstantPersistenceSnapshot
  ) async throws -> Bool {
    await enterOperationGate()
    do {
      for _ in 0..<5 {
        recordActorHop(.persistence)
        let state = try await persistence.loadState()
        let nextSnapshot = try transform(state.snapshot)
        if nextSnapshot == state.snapshot {
          recordActorHop(.store)
          await replaceStoreSnapshot(state.snapshot.store)
          installedStoreRevisions.install(
            storeRevision: state.storeRevision,
            attributeRevision: state.attributeRevision
          )
          recordActorHop(.outbox)
          await outbox.replace(with: state.snapshot.outbox)
          await leaveOperationGate()
          return false
        }
        recordActorHop(.persistence)
        let receiptValidation = try await persistence.validatePreparedOptimisticEffectReceipts(
          state.snapshot.outbox,
          expectedOutboxRevision: state.outboxRevision
        )
        guard receiptValidation.matchesOutboxRevision else { continue }
        if let untrustedMutationID = receiptValidation.firstUntrustedMutationID {
          recordActorHop(.outbox)
          await outbox.replace(with: state.snapshot.outbox)
          throw unknownOptimisticOverlayState(
            id: untrustedMutationID,
            operation: "migrate local persistence snapshot '\(name)'"
          )
        }
        recordActorHop(.persistence)
        let didSave = try await persistence.saveSnapshot(
          nextSnapshot,
          replacing: state.snapshot,
          metadataEntries: [],
          expectedStoreRevision: state.storeRevision,
          expectedAttributeRevision: state.attributeRevision,
          expectedOutboxRevision: state.outboxRevision
        )
        if didSave {
          // A migration may rewrite both the materialized store and its
          // optimistic forward/inverse bodies. The original bodies were proven
          // against SQLite above, and the Runtime-prepared CAS atomically binds
          // the transformed bodies to the transformed store. Reinstall the
          // exact durable result so the in-memory store/outbox share that proof.
          recordActorHop(.persistence)
          let persistedState = try await persistence.loadState()
          recordActorHop(.store)
          await replaceStoreSnapshot(persistedState.snapshot.store)
          installedStoreRevisions.install(
            storeRevision: persistedState.storeRevision,
            attributeRevision: persistedState.attributeRevision
          )
          recordActorHop(.outbox)
          await outbox.replace(with: persistedState.snapshot.outbox)
          await leaveOperationGate()
          return true
        }
      }

      throw persistenceChangedDuringMigration(name: name)
    } catch {
      await leaveOperationGate()
      throw error
    }
  }

  @concurrent
  public func observe(
    _ plan: InstantQueryPlan,
    remotePageInfo: InstantQueryRemotePageInfo? = nil
  ) async -> AsyncStream<InstantQueryEmission> {
    await observeQueryLease(
      plan,
      remotePageInfo: remotePageInfo
    ).stream
  }

  @concurrent
  package func observeQueryLease(
    _ plan: InstantQueryPlan,
    remotePageInfo: InstantQueryRemotePageInfo? = nil
  ) async -> InstantQueryObservationLease {
    await observe(
      plan,
      remotePageInfo: remotePageInfo,
      connectsToLiveTransport: true
    )
  }

  @concurrent
  package func observeLocally(
    _ plan: InstantQueryPlan
  ) async -> AsyncStream<InstantQueryEmission> {
    await observeLocallyLease(plan).stream
  }

  @concurrent
  package func observeLocallyLease(
    _ plan: InstantQueryPlan
  ) async -> InstantQueryObservationLease {
    await observe(
      plan,
      remotePageInfo: nil,
      connectsToLiveTransport: false
    )
  }

  private func observe(
    _ plan: InstantQueryPlan,
    remotePageInfo: InstantQueryRemotePageInfo?,
    connectsToLiveTransport: Bool
  ) async -> InstantQueryObservationLease {
    let cancellation = InstantAsyncCancellationOwner()
    if Task.isCancelled { cancellation.cancelBeforeSetupCompletes() }
    return await withTaskCancellationHandler {
      let observation = await prepareObservation(
        plan,
        remotePageInfo: remotePageInfo,
        connectsToLiveTransport: connectsToLiveTransport
      )
      cancellation.install(cancelAndWait: observation.cancel)
      let lease = InstantQueryObservationLease(
        stream: observation.stream,
        cancel: {
          cancellation.cancel()
          await cancellation.wait()
        }
      )
      if cancellation.completeSetup() {
        await cancellation.wait()
        return .finished()
      }
      return lease
    } onCancel: {
      cancellation.cancelBeforeSetupCompletes()
    }
  }

  private func prepareObservation(
    _ plan: InstantQueryPlan,
    remotePageInfo: InstantQueryRemotePageInfo?,
    connectsToLiveTransport: Bool
  ) async -> InstantQueryObservationLease {
    let startupStopwatch = configuration.startupTrace.started(
      "query.observe",
      metadata: ["namespace": plan.namespace]
    )
    InstantDiagnostics.shared.record(
      .info,
      subsystem: "instant-swift-data-core",
      category: "query",
      event: "query-observation.started",
      message: "Started observing an Instant query.",
      metadata: [
        "appID": configuration.appID,
        "namespace": plan.namespace,
        "transport": connectsToLiveTransport && configuration.liveTransport != nil
          ? "websocket" : "local-cache",
      ],
      correlationID: plan.id
    )
    guard !Task.isCancelled else {
      return Self.finishedQueryObservationLease()
    }
    // Bootstrap hydrates the in-memory store once. Query declarations must not reread the whole
    // SQLite file or wait for connection/authentication work; subsequent local and remote
    // mutations update this actor-isolated store directly.
    recordActorHop(.store)
    let schemaSnapshotStopwatch = configuration.startupTrace.stopwatch()
    // The store's own index, and only the deferred attributes for hydration, which reads no others: sorting the phone's
    // 2,283 attributes and indexing them again cost each observation open about 4 MB (#1150).
    let attributeStore = await store.attributeStoreSnapshot()
    let attributes = configuration.deferredValueResidency.attributeIDs.sorted()
      .compactMap { attributeStore.exactAttribute(id: $0) }
    guard !Task.isCancelled else {
      return Self.finishedQueryObservationLease()
    }
    configuration.startupTrace.completed(
      "query.schema-snapshot",
      since: schemaSnapshotStopwatch,
      metadata: ["namespace": plan.namespace]
    )
    if let issue = TripleIndexes.validate(plan, attributes: attributeStore) {
      InstantDiagnostics.shared.record(
        .warning,
        subsystem: "instant-swift-data-core",
        category: "query",
        event: "query-observation.validation-failed",
        message: "Query observation failed schema validation and will emit no values.",
        metadata: ["namespace": plan.namespace],
        correlationID: plan.id
      )
      // A stream that stays empty forever reads exactly like a namespace with no rows, which is
      // how a device kept serving stale data for weeks without anyone noticing. Say it out loud.
      reportIssue(
        """
        Instant will emit nothing for the '\(plan.namespace)' query '\(plan.id)'.

        \(issue.message)

        \(issue.recovery)
        """
      )
      return InstantQueryObservationLease(
        stream: Self.emptyObservation(plan),
        cancel: {}
      )
    }
    let usesLiveTransport = connectsToLiveTransport && configuration.liveTransport != nil
    let liveRegistration: (query: InstantLiveJSONValue, key: String)?
    if usesLiveTransport {
      do {
        let query = try InstantLiveQueryEncoder.encode(plan)
        liveRegistration = (
          query: query,
          key: try InstantLiveQueryEncoder.registrationKey(for: query)
        )
      } catch {
        liveRegistration = nil
        InstantDiagnostics.shared.record(
          error: error,
          subsystem: "instant-swift-data-core",
          category: "query",
          event: "query-observation.encoding-failed",
          message: "Could not encode a live query observation.",
          metadata: ["namespace": plan.namespace],
          correlationID: plan.id
        )
      }
    } else {
      liveRegistration = nil
    }

    // #1131: the registration's own hold records it and installs its observation, nothing more. A closed result loads
    // back before it, in holds of its own, under the key's registration lease (the prune keeps the result meanwhile, and
    // a second observer of the query waits for it); the add-query goes out after it.
    var registrationLease: InstantLiveQueryRegistrations.Lease?
    defer { if let registrationLease { liveQueryRegistrations.end(registrationLease) } }
    if let liveRegistration {
      registrationLease = await liveQueryRegistrations.begin(liveRegistration.key)
      guard !Task.isCancelled else { return Self.finishedQueryObservationLease() }
      let reloaded = await reloadUnloadedLiveQueryResult(registrationKey: liveRegistration.key, plan: plan)
      do {
        try await enterOperationGateUnlessCancelled(
          operation: "observe standard live query",
          priority: .interactive,
          writes: []
        )
      } catch {
        return Self.finishedQueryObservationLease()
      }
      guard !Task.isCancelled else {
        await leaveOperationGate()
        return Self.finishedQueryObservationLease()
      }
      // A prune whose batch had captured the open queries before this lease could unload the result after the read
      // above found none: the check under this hold catches it, as before #1131.
      if !reloaded {
        operationGate.markHolderPhase("reload \(plan.namespace)")
        await reloadUnloadedLiveQueryResult(registrationKey: liveRegistration.key, plan: plan, holdingOperationGate: true)
      }
      // #1796: a stall or wait report names the query whose registration holds the gate. A tablet's launch logged one
      // holding it 4,583 ms with 7 callers queued, its connect among them, and nothing said which query it was.
      operationGate.markHolderPhase("answer \(plan.namespace)")
    }
    // #1493: the store yields into the stream the consumer reads, and a live query's server error writes into it too.
    let output = InstantObservationOutput(reportsServerErrors: liveRegistration != nil)
    recordActorHop(.store)
    let localRegistrationStopwatch = configuration.startupTrace.stopwatch()
    let storeObservation = await store.observeQueryLease(
      plan,
      remotePageInfo: remotePageInfo,
      output: output,
      onCancellationStarted:
        configuration.onStandardQueryObservationCleanupStartedForTesting
    )
    configuration.startupTrace.completed(
      "query.local-registration",
      since: localRegistrationStopwatch,
      metadata: ["namespace": plan.namespace]
    )
    configuration.startupTrace.completed(
      "query.local-observer",
      since: startupStopwatch,
      metadata: ["namespace": plan.namespace]
    )
    if Task.isCancelled {
      if liveRegistration != nil {
        await leaveOperationGate()
      }
      await storeObservation.cancel()
      return Self.finishedQueryObservationLease()
    }
    guard let liveRegistration else {
      if !usesLiveTransport {
        InstantDiagnostics.shared.record(
          .debug,
          subsystem: "instant-swift-data-core",
          category: "query",
          event: "query-observation.local-registered",
          message: "Registered a local-cache query observation.",
          metadata: ["namespace": plan.namespace],
          correlationID: plan.id
        )
      }
      let observation = queryObservationLease(
        output: output,
        plan: plan,
        attributes: attributes,
        onTermination: { await storeObservation.cancel() }
      )
      let lease = Self.queryObservationLease(observation)
      if Task.isCancelled {
        await lease.cancel()
        return Self.finishedQueryObservationLease()
      }
      return lease
    }
    let query = liveRegistration.query
    let registrationKey = liveRegistration.key
    do {
      try await instantLiveWithTimeout(
        operation: "install standard live query local observation",
        timeoutMilliseconds: 5_000
      ) {
        try await self.configuration.onStandardQuerySetupCheckpointForTesting?(
          .localObservationInstalled
        )
        try Task.checkCancellation()
      }
      try Task.checkCancellation()
    } catch {
      await leaveOperationGate()
      await storeObservation.cancel()
      return Self.finishedQueryObservationLease()
    }
    await liveQueryResultState.retain(key: registrationKey)
    if Task.isCancelled {
      await leaveOperationGate()
      async let cancelStore: Void = storeObservation.cancel()
      async let releaseResult: Void = liveQueryResultState.release(key: registrationKey)
      _ = await (cancelStore, releaseResult)
      return Self.finishedQueryObservationLease()
    }

    // The registration's end, run once when the observation ends: the store's observer, the result's retention and the
    // server's subscription, in that order.
    let endLiveRegistration: @Sendable () async -> Void = { [weak self] in
      await storeObservation.cancel()
      guard let self else { return }
      await self.liveQueryResultState.release(key: registrationKey)
      do {
        if try await self.liveSession.unregisterQuery(
          key: registrationKey,
          clientEventID: self.configuration.makeID()
        ) {
          // #541: its last registration ended.
          await self.liveQueryAcknowledgements.forget(key: registrationKey)
        }
        InstantDiagnostics.shared.record(
          .debug,
          subsystem: "instant-swift-data-core",
          category: "query",
          event: "query-observation.live-unregistered",
          message: "Unregistered a live Instant query observation.",
          metadata: ["registrationKey": registrationKey],
          correlationID: plan.id
        )
      } catch {
        await self.configuration
          .onLiveQueryUnregisterFailureBeforeConnectionErrorForTesting?()
        InstantDiagnostics.shared.record(
          error: error,
          subsystem: "instant-swift-data-core",
          category: "query",
          event: "query-observation.unregister-failed",
          message: "Could not unregister a live Instant query observation.",
          correlationID: plan.id
        )
      }
    }

    // #1131: the record lands under the gate, where the prune reads the active queries; the send waits for the socket
    // outside it, so a stalled socket holds no other caller.
    let owedSend = await liveSession.recordQueryRegistration(query, key: registrationKey)
    if let registrationLease { liveQueryRegistrations.end(registrationLease) }
    await leaveOperationGate()
    do {
      if let owedSend {
        try await liveSession.sendQueryRegistration(owedSend, clientEventID: configuration.makeID())
      }
      try Task.checkCancellation()
      let isLiveSessionOpen = await liveSession.isOpen
      configuration.startupTrace.milestone(
        "query.live-registration",
        metadata: [
          "namespace": plan.namespace,
          "state": isLiveSessionOpen ? "registered" : "pending",
        ]
      )
      InstantDiagnostics.shared.record(
        isLiveSessionOpen ? .notice : .debug,
        subsystem: "instant-swift-data-core",
        category: "query",
        event: isLiveSessionOpen
          ? "query-observation.live-registered"
          : "query-observation.live-pending",
        message: isLiveSessionOpen
          ? "Registered a live Instant query observation."
          : "The live query will register automatically when the WebSocket session opens.",
        metadata: [
          "namespace": plan.namespace,
          "registrationKey": registrationKey,
          "autoConnect": String(configuration.autoConnectLiveTransport),
          "liveSessionOpen": String(isLiveSessionOpen),
        ],
        correlationID: plan.id
      )
    } catch is CancellationError {
      await endLiveRegistration()
      return Self.finishedQueryObservationLease()
    } catch {
      // The registration stays recorded, so the reconnect after this failed send sends it again.
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "query",
        event: "query-observation.registration-failed",
        message: "Could not register a live Instant query observation.",
        metadata: ["namespace": plan.namespace],
        correlationID: plan.id
      )
    }
    if Task.isCancelled {
      await endLiveRegistration()
      return Self.finishedQueryObservationLease()
    }
    let observation = await liveQueryObservationLease(
      output: output,
      plan: plan,
      attributes: attributes,
      registrationKey: registrationKey,
      endLiveRegistration: endLiveRegistration
    )
    let lease = Self.queryObservationLease(observation)
    if Task.isCancelled {
      await lease.cancel()
      return Self.finishedQueryObservationLease()
    }
    return lease
  }

  /// - Parameter seedsFromStoredResult: Whether the chunk may start from the page info of a result stored for the same
  ///   query earlier, so a relaunch shows the last known page before the server answers. Pass `false` for a chunk whose
  ///   first answer decides where the window is: it then starts from an active registration's page info or waits for
  ///   the server, because a stored answer can predate rows that arrived since (#300).
  func observeLiveInfiniteQueryChunk(
    _ plan: InstantQueryPlan,
    seedsFromStoredResult: Bool = true,
    onCancellationStarted: (@Sendable () async -> Void)? = nil,
    onDeferredValueHydrationFailure:
      (@Sendable (InstantError) async -> Void)? = nil
  ) async throws -> InstantLiveInfiniteQueryChunkObservation {
    let attributes = await store.attributeSnapshot()
    try Task.checkCancellation()
    guard configuration.liveTransport != nil else {
      return try await localInfiniteQueryChunkObservation(
        plan,
        attributes: attributes,
        onCancellationStarted: onCancellationStarted,
        onDeferredValueHydrationFailure: onDeferredValueHydrationFailure
      )
    }

    let query: InstantLiveJSONValue
    let registrationKey: String
    do {
      query = try InstantLiveQueryEncoder.encode(plan)
      registrationKey = try InstantLiveQueryEncoder.registrationKey(for: query)
    } catch {
      try Task.checkCancellation()
      recordLiveOperationFailure(
        error,
        category: "query",
        event: "query-observation.encoding-failed",
        message: "Could not encode a live infinite query observation."
      )
      return try await localInfiniteQueryChunkObservation(
        plan,
        attributes: attributes,
        onCancellationStarted: onCancellationStarted,
        onDeferredValueHydrationFailure: onDeferredValueHydrationFailure
      )
    }

    // A page whose answer about the rows above it must come from the server never seeds from a stored result. A closed
    // one loads back before the registration's hold, under the key's registration lease, as a standard query's does
    // (#1131). Retained first, so the reload records the page info it brings back.
    let registrationLease = await liveQueryRegistrations.begin(registrationKey)
    defer { liveQueryRegistrations.end(registrationLease) }
    await liveQueryResultState.retain(key: registrationKey)
    let reloaded = seedsFromStoredResult
      ? await reloadUnloadedLiveQueryResult(registrationKey: registrationKey, plan: plan)
      : false
    do {
      try await enterOperationGateUnlessCancelled(
        operation: "observe live infinite query chunk",
        priority: .interactive
      )
    } catch {
      await liveQueryResultState.release(key: registrationKey)
      throw error
    }
    if seedsFromStoredResult, !reloaded {
      operationGate.markHolderPhase("reload \(plan.namespace)")
      await reloadUnloadedLiveQueryResult(registrationKey: registrationKey, plan: plan, holdingOperationGate: true)
    }
    // #1796: named as a standard query's registration is; a page's held the gate 2,852 ms on a tablet, unnamed.
    operationGate.markHolderPhase("answer \(plan.namespace)")
    let existingPageInfo: InstantQueryPageInfo?
    do {
      existingPageInfo = try await instantLiveWithTimeout(
        operation: "load live infinite query page info",
        timeoutMilliseconds: 5_000
      ) {
        await self.configuration.onLiveInfiniteQuerySetupCheckpointForTesting?(
          .beforePersistedPageInfoLoad
        )
        try Task.checkCancellation()
        guard seedsFromStoredResult else {
          return await self.liveQueryResultState.pageInfo(for: registrationKey)
        }
        return await self.liveQueryPageInfo(for: registrationKey)
      }
      try Task.checkCancellation()
    } catch {
      await leaveOperationGate()
      await liveQueryResultState.release(key: registrationKey)
      throw error
    }
    // #1493: the store yields into the stream the chunk's reader reads, and the query's server error writes into it.
    let output = InstantObservationOutput(reportsServerErrors: true)
    let storeObservation = await store.observeLiveQueryLease(
      plan,
      registrationKey: registrationKey,
      remotePageInfo: existingPageInfo.map(InstantQueryRemotePageInfo.ready) ?? .waiting,
      output: output,
      onCancellationStarted: onCancellationStarted
    )
    // The registration's end, run once when the chunk's observation ends.
    let endLiveRegistration: @Sendable () async -> Void = { [weak self] in
      await storeObservation.cancel()
      guard let self else { return }
      await self.liveQueryResultState.release(key: registrationKey)
      do {
        if try await self.liveSession.unregisterQuery(
          key: registrationKey,
          clientEventID: self.configuration.makeID()
        ) {
          // #541: its last registration ended.
          await self.liveQueryAcknowledgements.forget(key: registrationKey)
        }
      } catch {
        self.recordLiveOperationFailure(
          error,
          category: "query",
          event: "query-observation.unregister-failed",
          message: "Could not unregister a live Instant infinite query observation."
        )
      }
    }
    do {
      try await instantLiveWithTimeout(
        operation: "install live infinite query local observation",
        timeoutMilliseconds: 5_000
      ) {
        await self.configuration.onLiveInfiniteQuerySetupCheckpointForTesting?(
          .localObservationInstalled
        )
        try Task.checkCancellation()
      }
      try Task.checkCancellation()
    } catch is CancellationError {
      await leaveOperationGate()
      await endLiveRegistration()
      throw CancellationError()
    } catch {
      await leaveOperationGate()
      await endLiveRegistration()
      throw error
    }
    // #1131: recorded under the gate, sent after it, as a standard query's registration is.
    let owedSend = await liveSession.recordQueryRegistration(query, key: registrationKey)
    liveQueryRegistrations.end(registrationLease)
    await leaveOperationGate()
    do {
      if let owedSend {
        try await liveSession.sendQueryRegistration(owedSend, clientEventID: configuration.makeID())
      }
      try Task.checkCancellation()
    } catch is CancellationError {
      await endLiveRegistration()
      throw CancellationError()
    } catch {
      recordLiveOperationFailure(
        error,
        category: "query",
        event: "query-observation.registration-failed",
        message: "Could not register a live Instant infinite query observation."
      )
    }
    let observation = await liveQueryObservationLease(
      output: output,
      plan: plan,
      attributes: attributes,
      registrationKey: registrationKey,
      onDeferredValueHydrationFailure: onDeferredValueHydrationFailure,
      endLiveRegistration: endLiveRegistration
    )
    return InstantLiveInfiniteQueryChunkObservation(stream: observation.stream, cancel: observation.cancel)
  }

  /// A chunk observed from this device's store only.
  private func localInfiniteQueryChunkObservation(
    _ plan: InstantQueryPlan,
    attributes: [InstantAttribute],
    onCancellationStarted: (@Sendable () async -> Void)?,
    onDeferredValueHydrationFailure: (@Sendable (InstantError) async -> Void)?
  ) async throws -> InstantLiveInfiniteQueryChunkObservation {
    let output = InstantObservationOutput()
    let storeObservation = await store.observeInfiniteQueryLease(
      plan,
      output: output,
      onCancellationStarted: onCancellationStarted
    )
    let observation = queryObservationLease(
      output: output,
      plan: plan,
      attributes: attributes,
      onDeferredValueHydrationFailure: onDeferredValueHydrationFailure
    ) {
      await storeObservation.cancel()
    }
    do {
      try Task.checkCancellation()
    } catch {
      await observation.cancel()
      throw error
    }
    return InstantLiveInfiniteQueryChunkObservation(stream: observation.stream, cancel: observation.cancel)
  }

  /// A live query observation's lease: the query's server error writes into `output` from now on (#360), and the
  /// observation's end stops that and ends the registration (`endLiveRegistration`).
  ///
  /// Upstream `Reactor.js` `notifyQueryError` calls the query's callbacks with `{ error }`, and the next result
  /// replaces it. Swift keeps the values in the same emission, because a local-first observer must not lose what it
  /// shows when the server stalls. The error was merged in by three tasks per observation, each resumed by every
  /// emission; the output takes it under the lock it writes emissions under (#1493).
  private func liveQueryObservationLease(
    output: InstantObservationOutput,
    plan: InstantQueryPlan,
    attributes: [InstantAttribute],
    registrationKey: String,
    onDeferredValueHydrationFailure: (@Sendable (InstantError) async -> Void)? = nil,
    endLiveRegistration: @escaping @Sendable () async -> Void
  ) async -> InstantLiveInfiniteQueryChunkObservationLease<InstantQueryEmission> {
    let liveQueryErrors = self.liveQueryErrors
    let errorRegistration = await liveQueryErrors.register(output, for: registrationKey)
    return queryObservationLease(
      output: output,
      plan: plan,
      attributes: attributes,
      onDeferredValueHydrationFailure: onDeferredValueHydrationFailure
    ) {
      async let endErrorReports: Void = liveQueryErrors.remove(errorRegistration, for: registrationKey)
      async let endRegistration: Void = endLiveRegistration()
      _ = await (endErrorReports, endRegistration)
    }
  }

  /// A query observation's lease (#1493): its consumer reads `output` in its own pull, and `onTermination` runs once,
  /// on whichever comes first of the lease's cancel, the consumer leaving (its task cancelled while it waits, or the
  /// stream dropped) and its deferred values failing.
  ///
  /// The store's stream reached its consumer through two forwarding tasks, a task and a stream each, around a stage of
  /// their own for deferred values; an emission resumed each of them in turn.
  private func queryObservationLease(
    output: InstantObservationOutput,
    plan: InstantQueryPlan,
    attributes: [InstantAttribute],
    onDeferredValueHydrationFailure: (@Sendable (InstantError) async -> Void)? = nil,
    onTermination: @escaping @Sendable () async -> Void
  ) -> InstantLiveInfiniteQueryChunkObservationLease<InstantQueryEmission> {
    let termination = InstantLiveObservationTermination(onTermination)
    let cancel: @Sendable () async -> Void = {
      // The consumer's waiting pull returns first; the cleanup's awaits come after it.
      output.finish()
      await termination.run()
    }
    output.onTermination {
      Task { await termination.run() }
    }
    return InstantLiveInfiniteQueryChunkObservationLease(
      stream: InstantObservationConsumerStream.make(
        output.stream,
        step: deferredValueHydrationStep(
          plan: plan,
          attributes: attributes,
          onFailure: onDeferredValueHydrationFailure
        ),
        onRelease: { Task { await cancel() } }
      ),
      cancel: cancel
    )
  }

  /// How a consumer's pull reads the deferred values `plan` selects into an emission, or nil when it selects none
  /// (#1493). It ran in a task of its own per observation, ahead of the consumer.
  private func deferredValueHydrationStep(
    plan: InstantQueryPlan,
    attributes: [InstantAttribute],
    onFailure: (@Sendable (InstantError) async -> Void)?
  ) -> (@concurrent @Sendable (InstantQueryEmission) async -> InstantObservationPullStep<InstantQueryEmission>)? {
    guard configuration.deferredValueResidency.hasRequestedAttributes(
      for: plan,
      attributes: attributes
    ) else {
      return nil
    }
    return { [weak self] emission in
      guard let self else { return .end }
      do {
        try Task.checkCancellation()
        await self.configuration.onDeferredQueryEmissionHydrationStartingForTesting?(
          emission.sequence
        )
        guard
          let hydrated = try await self.hydrateDeferredValuesIfCurrent(
            in: emission,
            plan: plan,
            attributes: attributes
          )
        else { return .skip }
        await self.configuration.onLiveInfiniteQueryDeferredHydrationAcquiredForTesting?(
          hydrated.values.count
        )
        try Task.checkCancellation()
        return .deliver(hydrated)
      } catch is CancellationError {
        return .end
      } catch {
        let failure = self.deferredValueHydrationFailure(error, plan: plan)
        await onFailure?(failure)
        return .end
      }
    }
  }

  package func deferredValueHydrationFailure(
    _ error: Error,
    plan: InstantQueryPlan
  ) -> InstantError {
    var failure = (error as? InstantError) ?? InstantError(
      code: .persistenceFailed,
      operation: "hydrate deferred infinite query values",
      namespace: plan.namespace,
      message: String(describing: error),
      recovery: "Inspect the local SQLite cache, then restart this query subscription."
    )
    failure.code = .persistenceFailed
    failure.operation = "hydrate deferred infinite query values"
    if failure.namespace == nil {
      failure.namespace = plan.namespace
    }
    // A hydration whose subscriber left can fail as its store's files go away, and nobody waits for its values (#1006):
    // say so at debug, not as an issue.
    guard !Task.isCancelled else {
      InstantDiagnostics.shared.record(
        .debug,
        subsystem: "instant-swift-data-core",
        category: "query",
        event: "query.deferred-value-hydration-ended-after-cancellation",
        message: "A cancelled query's deferred-value hydration failed: \(failure.message)",
        metadata: ["namespace": plan.namespace],
        correlationID: plan.id
      )
      return failure
    }
    InstantDiagnostics.shared.record(
      error: failure,
      subsystem: "instant-swift-data-core",
      category: "query",
      event: "query.deferred-value-hydration-failed",
      message: "Could not hydrate selected deferred values from the local cache.",
      metadata: ["namespace": plan.namespace],
      correlationID: plan.id
    )
    reportIssue(
      "Instant could not hydrate selected deferred values for query '\(plan.id)': \(failure)"
    )
    return failure
  }

  private func hydrateDeferredValues(
    in emission: InstantQueryEmission,
    plan: InstantQueryPlan,
    rootEntityIDs: Set<String>? = nil,
    attributes: [InstantAttribute]
  ) async throws -> InstantQueryEmission {
    try await hydrateDeferredValuesReportingEntities(
      in: emission,
      plan: plan,
      rootEntityIDs: rootEntityIDs,
      attributes: attributes
    ).emission
  }

  /// ``hydrateDeferredValues(in:plan:rootEntityIDs:attributes:)``, and the entities whose deferred values it read: a read
  /// made without the operation gate waits only for a holder that may be writing them (#1006).
  private func hydrateDeferredValuesReportingEntities(
    in emission: InstantQueryEmission,
    plan: InstantQueryPlan,
    rootEntityIDs: Set<String>? = nil,
    attributes: [InstantAttribute]
  ) async throws -> (emission: InstantQueryEmission, readEntityIDs: Set<String>) {
    let requests = configuration.deferredValueResidency.hydrationRequests(
      for: plan,
      values: emission.values,
      rootEntityIDs: rootEntityIDs,
      attributes: attributes
    )
    let hydrated = try await hydrateDeferredValues(
      in: emission,
      requests: requests,
      plan: plan,
      attributes: attributes
    )
    return (hydrated, requests.reduce(into: Set<String>()) { $0.formUnion($1.entityIDs) })
  }

  private func hydrateDeferredValues(
    in emission: InstantQueryEmission,
    requests: [InstantDeferredValueHydrationRequest],
    plan: InstantQueryPlan,
    attributes: [InstantAttribute]
  ) async throws -> InstantQueryEmission {
    guard !requests.isEmpty else { return emission }
    var triples: [InstantTriple] = []
    for request in requests {
      triples.append(
        contentsOf: try await loadDeferredValuesBesideWrites(
          attributeIDs: request.attributeIDs,
          entityIDs: request.entityIDs
        )
      )
    }
    return configuration.deferredValueResidency.hydrating(
      emission,
      for: plan,
      with: triples,
      attributes: attributes
    )
  }

  /// Deferred values read on the store's read connection, beside the persistence actor's writes (#1006): a device's server
  /// apply's SQLite commit held that actor 3 to 6 seconds while a transcript's text waited to be read. If the
  /// read connection fails, the values are read on the persistence actor, as before.
  private func loadDeferredValuesBesideWrites(
    attributeIDs: Set<String>,
    entityIDs: Set<String>
  ) async throws -> [InstantTriple] {
    do {
      return try await persistence.readConnection.loadDeferredValues(attributeIDs: attributeIDs, entityIDs: entityIDs)
    } catch {
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "query",
        event: "query.local-read-connection-failed",
        message: "#1006 The local read connection could not read deferred values; reading them on the store instead.",
        metadata: ["entityCount": String(entityIDs.count)]
      )
      recordActorHop(.persistence)
      do {
        return try await persistence.loadDeferredValues(attributeIDs: attributeIDs, entityIDs: entityIDs)
      } catch let fallback {
        // Both reads failed: say what each one said.
        var failure = (fallback as? InstantError) ?? InstantError(
          code: .persistenceFailed,
          operation: "read deferred values",
          message: String(describing: fallback),
          recovery: "Inspect the local SQLite cache, then read again."
        )
        failure.message += " The read connection failed first: \(error)."
        throw failure
      }
    }
  }

  /// Whether a query emission can be hydrated as the query's current result. A read made without the operation gate
  /// checks it again afterwards with ``isStillCurrentAfterUngatedRead(queryID:emittedAt:readEntityIDs:)``.
  ///
  /// Checking the global sequence alone stranded observations: a write to an unrelated namespace
  /// advances it without refreshing this query, so the emission was dropped and no newer one ever
  /// came (Scribe: a timeline stuck on "Loading saved transcript…", a finished recording with no
  /// words). An emission is stale only when its query was refreshed after it; that refresh queued
  /// the newer emission, so dropping this one also never pairs old metadata with newer payloads.
  private func isStillCurrent(queryID: String, emittedAt sequence: Int64) async -> Bool {
    guard await store.currentSequence() != sequence else { return true }
    return await !store.wasRefreshed(queryID: queryID, after: sequence)
  }

  /// Hydrates a query emission's deferred values if it is still the query's current result.
  ///
  /// The SQLite read runs without the operation gate (#473): on Michael's iPhone at 13:17:46 a hydrate took the gate
  /// after a 12.3 s write and still held it at the kill, blocked in a SQLite `pread` that disk contention stalled, with
  /// seven callers queued behind it (freeze-185, section 1). A write that lands while the values are read commits to the
  /// store before it leaves the gate, so once no write holds the gate, whether the query was refreshed since the
  /// emission says whether the values still pair with its metadata
  /// (``isStillCurrentAfterUngatedRead(queryID:emittedAt:readEntityIDs:)``).
  private func hydrateDeferredValuesIfCurrent(
    in emission: InstantQueryEmission,
    plan: InstantQueryPlan,
    attributes: [InstantAttribute]
  ) async throws -> InstantQueryEmission? {
    guard configuration.deferredValueResidency.hasRequestedAttributes(
      for: plan,
      attributes: attributes
    ) else { return emission }
    // A newer emission is already queued: skip the read.
    guard await isStillCurrent(queryID: emission.queryID, emittedAt: emission.sequence) else { return nil }
    let hydrated = try await hydrateDeferredValuesReportingEntities(
      in: emission,
      plan: plan,
      attributes: attributes
    )
    guard
      try await isStillCurrentAfterUngatedRead(
        queryID: emission.queryID,
        emittedAt: emission.sequence,
        readEntityIDs: hydrated.readEntityIDs
      )
    else { return nil }
    return hydrated.emission
  }

  /// Whether an emission is still its query's current result after its deferred values were read without the
  /// operation gate (#473).
  ///
  /// Every write commits to the store before it leaves the gate. So when no caller holds the gate, every write that
  /// overlapped the read has committed, and ``isStillCurrent(queryID:emittedAt:)`` (which publishes any committed change
  /// first) says whether one of them refreshed the query: if so, a newer emission is queued and this one is dropped;
  /// if not, none of them touched the query's entities, and the values read pair with the emission. When the gate is
  /// held, the check takes it, for a moment instead of for the read: under the gate, no write is between its SQLite save
  /// and its store commit.
  ///
  /// A holder that named the entities it writes, and writes none of `readEntityIDs`, is not between a SQLite save and
  /// a store commit for them, so the check does not wait for it either (#1006): a device's server apply held the gate
  /// 4 to 7 seconds at a time, and every hydration queued behind it.
  private func isStillCurrentAfterUngatedRead(
    queryID: String,
    emittedAt sequence: Int64,
    readEntityIDs: Set<String>
  ) async throws -> Bool {
    await configuration.onDeferredValuesReadWithoutOperationGateForTesting?(queryID)
    if !operationGate.holderMayWrite(any: readEntityIDs) {
      return await isStillCurrent(queryID: queryID, emittedAt: sequence)
    }
    // It writes nothing either, so another query's check need not wait for it (#1133).
    try await enterOperationGateUnlessCancelled(
      operation: "check hydrated deferred query emission",
      priority: .interactive,
      writes: []
    )
    let current = await isStillCurrent(queryID: queryID, emittedAt: sequence)
    await leaveOperationGate()
    return current
  }

  @concurrent
  package func hydrateDeferredInfiniteQuerySnapshot(
    _ snapshot: InstantInfiniteQuerySnapshot,
    entityIDs: Set<String>,
    plan: InstantQueryPlan,
    attributes: [InstantAttribute]
  ) async throws -> InstantInfiniteQuerySnapshot? {
    guard configuration.deferredValueResidency.hasRequestedAttributes(
      for: plan,
      attributes: attributes
    ) else { return snapshot }
    guard await isStillCurrent(queryID: snapshot.queryID, emittedAt: snapshot.sequence) else { return nil }
    guard !entityIDs.isEmpty else { return snapshot }
    // Read without the operation gate, as `hydrateDeferredValuesIfCurrent` does (#473).
    let read = try await hydrateDeferredValuesReportingEntities(
      in: InstantQueryEmission(
        queryID: snapshot.queryID,
        sequence: snapshot.sequence,
        values: snapshot.values,
        pageInfo: snapshot.pageInfo
      ),
      plan: plan,
      rootEntityIDs: entityIDs,
      attributes: attributes
    )
    guard
      try await isStillCurrentAfterUngatedRead(
        queryID: snapshot.queryID,
        emittedAt: snapshot.sequence,
        readEntityIDs: read.readEntityIDs
      )
    else { return nil }
    var hydrated = snapshot
    hydrated.values = read.emission.values
    return hydrated
  }

  @concurrent
  public func query(_ plan: InstantQueryPlan) async throws -> [InstantEntitySnapshot] {
    try await queryOnce(plan).values
  }

  @concurrent
  public func queryOnce(_ plan: InstantQueryPlan) async throws -> InstantQueryEmission {
    let startedAt = Date()
    do {
      let usesLiveTransport: Bool
      if configuration.liveTransport != nil {
        if await liveSession.isOpen {
          usesLiveTransport = true
        } else if configuration.autoConnectLiveTransport {
          usesLiveTransport = try await persistedConnectionState() != .closed
        } else {
          usesLiveTransport = false
        }
      } else {
        usesLiveTransport = false
      }
      InstantDiagnostics.shared.record(
        .debug,
        subsystem: "instant-swift-data-core",
        category: "query",
        event: "query-once.started",
        message: "Started a one-shot Instant query.",
        metadata: [
          "appID": configuration.appID,
          "namespace": plan.namespace,
          "transport": usesLiveTransport ? "websocket" : "local-cache",
        ],
        correlationID: plan.id
      )
      let emission = try await usesLiveTransport
        ? queryOnceThroughLive(plan)
        : materializeLocalQueryOnce(plan, enforcesConnectionFreshness: true)
      InstantDiagnostics.shared.record(
        .debug,
        subsystem: "instant-swift-data-core",
        category: "query",
        event: "query-once.completed",
        message: "One-shot Instant query completed.",
        metadata: [
          "namespace": plan.namespace,
          "resultCount": String(emission.values.count),
          "sequence": String(emission.sequence),
          "durationMilliseconds": String(
            Int64((Date().timeIntervalSince(startedAt) * 1_000).rounded())
          ),
        ],
        correlationID: plan.id
      )
      return emission
    } catch let error as CancellationError {
      // The caller cancelled it; nothing failed (#1024).
      InstantDiagnostics.shared.record(
        .debug,
        subsystem: "instant-swift-data-core",
        category: "query",
        event: "query-once.cancelled",
        message: "A one-shot Instant query was cancelled.",
        metadata: ["namespace": plan.namespace],
        correlationID: plan.id
      )
      throw error
    } catch {
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "query",
        event: "query-once.failed",
        message: "One-shot Instant query failed.",
        metadata: [
          "namespace": plan.namespace,
          "durationMilliseconds": String(
            Int64((Date().timeIntervalSince(startedAt) * 1_000).rounded())
          ),
        ],
        correlationID: plan.id
      )
      throw error
    }
  }

  private func queryOnceThroughLive(_ plan: InstantQueryPlan) async throws -> InstantQueryEmission {
    let query = try InstantLiveQueryEncoder.encode(plan)
    let registrationKey = try InstantLiveQueryEncoder.registrationKey(for: query)
    // Library-78, item 7: rows already on the device answer without waiting on the socket. When a subscription of this
    // exact query (same where, order, limit, cursors, fields, and includes) was answered by the server on the open
    // socket and has not failed since, the store holds the server's result for it and every refresh since, which is
    // what upstream's add-query-exists answer resolves to, minus the round trip. That round trip waited behind
    // Scribe's backlog of server frames for 5 s and more (#307's Copy Transcript failure). Every other query asks the
    // server as before; a local-only read stays the injected local-only client's job (ADR 0001).
    // Read before the answered check: the receive loop records an answer before its acknowledgement, so either this
    // query is answered here, or any acknowledgement after this revision ends the wait below.
    let observedRevision = await liveQueryAcknowledgements.revision(for: registrationKey)
    recordActorHop(.liveSession)
    if await liveSession.isAnsweredOnCurrentSocket(key: registrationKey) {
      let pageInfo = await liveQueryPageInfo(for: registrationKey)
      let emission = try await materializeLocalQueryOnce(
        plan,
        remotePageInfo: pageInfo.map(InstantQueryRemotePageInfo.ready)
      )
      InstantDiagnostics.shared.record(
        .debug,
        subsystem: "instant-swift-data-core",
        category: "query",
        event: "query-once.answered-from-subscription",
        message: "Answered a one-shot query from the device: the server answered the same live query on this socket.",
        metadata: ["registrationKey": registrationKey, "resultCount": String(emission.values.count)],
        correlationID: plan.id
      )
      return emission
    }
    await liveQueryResultState.retain(key: registrationKey)
    let cleanupOwner = InstantAsyncCancellationOwner(
      cancelAndWait: { [self] in
        await liveQueryResultState.release(key: registrationKey)
        let ended = try? await liveSession.unregisterQuery(
          key: registrationKey,
          clientEventID: configuration.makeID()
        )
        if ended == true {
          await endedOneShotQueries.insert(registrationKey)
          // #541: its last registration ended.
          await liveQueryAcknowledgements.forget(key: registrationKey)
        }
      }
    )
    let emission: InstantQueryEmission
    do {
      try Task.checkCancellation()

      // Match Reactor.queryOnce + _flushPendingMessages: record the query before
      // reconnecting so an opening session sends add-query ahead of its durable
      // mutation backlog. Recorded under the gate, sent after it (#1131, #1135): the send held the gate p50 12.8 ms a
      // read in #1074's `recording` exercise, on a socket that never waits.
      await enterOperationGate(priority: .interactive, writes: [])
      let owedSend = await liveSession.recordQueryRegistration(
        query,
        key: registrationKey,
        requiresServerAcknowledgement: true
      )
      await leaveOperationGate()
      if let owedSend {
        do {
          try await liveSession.sendQueryRegistration(owedSend, clientEventID: configuration.makeID())
        } catch is InstantReceiverOwnedLiveSessionSendFailure {
          // #1796: the socket died before its receiver took the death. The registration stays recorded and the next
          // session's init sends it with every registered query, as an observer's registration does and as upstream
          // `Reactor.js` sends a queryOnce's add-query from `_flushPendingMessages` on the next `init-ok`; the wait
          // below spans the reconnect. A tablet resuming from 229 s suspended failed a read this way in 0 ms while its
          // connection still read as open.
        }
      }
      try await ensureLiveConnectionIfNeeded()

      do {
        try await waitForLiveQueryAcknowledgement(key: registrationKey, after: observedRevision)
      } catch {
        if let error = error as? InstantError,
          error.operation == "run Instant live query",
          error.code == .permissionRejected || error.code == .validationFailed
        {
          InstantDiagnostics.shared.record(
            error: error,
            subsystem: "instant-swift-data-core",
            category: "query",
            event: "query.live-rejected",
            message: "Live query was rejected by Instant validation or permissions.",
            metadata: ["registrationKey": registrationKey],
            correlationID: plan.id
          )
          throw error
        }
        // #1024: the caller cancelled this query, its answer did not come in time, or the server answered it with an
        // error. That query fails; the socket does not, so the connection's state stays what the socket is. Upstream
        // `Reactor.js` rejects only the query's promise (`QUERY_ONCE_TIMEOUT`, `notifyQueryOnceError`) and sets
        // `ERRORED` only when `init` fails. A cancellation is no timeout, so it is not logged as one.
        if !(error is CancellationError) {
          InstantDiagnostics.shared.record(
            error: error,
            subsystem: "instant-swift-data-core",
            category: "query",
            event: "query.live-ack-timeout",
            message:
              "Live query did not receive a server acknowledgement within the timeout.",
            metadata: [
              "registrationKey": registrationKey,
              "namespace": plan.namespace,
              "timeoutMilliseconds": String(configuration.liveQueryAcknowledgementStallMilliseconds),
              "limitMilliseconds": String(configuration.liveQueryAcknowledgementLimitMilliseconds),
            ],
            correlationID: plan.id
          )
        }
        throw error
      }
      try await configuration.onLiveQueryOnceAcknowledgedForTesting?()
      try Task.checkCancellation()
      let pageInfo = await liveQueryPageInfo(for: registrationKey)
      emission = try await materializeLocalQueryOnce(
        plan,
        remotePageInfo: pageInfo.map(InstantQueryRemotePageInfo.ready)
      )
    } catch {
      cleanupOwner.finish()
      await cleanupOwner.wait()
      throw error
    }
    cleanupOwner.finish()
    await cleanupOwner.wait()
    try Task.checkCancellation()
    return emission
  }

  /// Waits for the server's answer to a one-shot read's `add-query` while the connection moves (#1796).
  ///
  /// The read fails once `liveQueryAcknowledgementStallMilliseconds` pass in which the connection received no frame
  /// and applied none, or `liveQueryAcknowledgementLimitMilliseconds` pass in all. It waited a fixed 5 s, and every
  /// one-shot read on a tablet whose applier was minutes behind failed that way while its socket was open and frames
  /// kept applying: 1,085 `$files` lookups in 93 minutes (#1768), and the "Network or live transport failed" its
  /// playback screen showed on 2026-11-04 (#1796). Upstream `Reactor.js` waits 30 s (`QUERY_ONCE_TIMEOUT`) whatever
  /// the connection does.
  private func waitForLiveQueryAcknowledgement(key: String, after observedRevision: Int) async throws {
    let stallMilliseconds = configuration.liveQueryAcknowledgementStallMilliseconds
    let limit = Duration.milliseconds(configuration.liveQueryAcknowledgementLimitMilliseconds)
    let clock = ContinuousClock()
    let started = clock.now
    var progress = await liveSession.receiveProgress()
    while true {
      do {
        try await instantLiveWithTimeout(
          operation: "run Instant live query",
          timeoutMilliseconds: stallMilliseconds,
          sleep: { milliseconds in
            try await instantLiveDefaultTimeoutSleep(milliseconds)
            throw InstantLiveQueryAnswerStillOwed()
          }
        ) {
          try await self.liveQueryAcknowledgements.wait(for: key, after: observedRevision)
        }
        return
      } catch is InstantLiveQueryAnswerStillOwed {
        let waited = clock.now - started
        let current = await liveSession.receiveProgress()
        let moved =
          switch (progress, current) {
          case let (earlier?, current?): current.moved(since: earlier)
          case (nil, .some): true
          case (_, nil): false
          }
        if moved, waited < limit {
          progress = current
          continue
        }
        let waitedMilliseconds = InstantLiveReceiveMeter.milliseconds(waited)
        throw InstantError(
          code: .networkFailed,
          operation: "run Instant live query",
          message: moved
            ? "Instant's answer did not arrive within \(waitedMilliseconds) ms, while the connection kept "
              + "receiving or applying the frames ahead of it."
            : "Timed out after \(waitedMilliseconds)ms waiting for Instant live transport: the connection received "
              + "and applied no frame in the last \(stallMilliseconds) ms.",
          recovery: moved
            ? "The device is applying a backlog from the server; read again once it has caught up."
            : "Check the Instant WebSocket endpoint, credentials, and server response."
        )
      }
    }
  }

  /// One answer to `plan` from this device's store, for the local reader (#1006).
  ///
  /// It answers from the in-memory store, deferred values hydrated as a local observation's first answer's are, and,
  /// when `plan` filters by an attribute the ``InstantLocalLookupPolicy`` names, from the entities this device keeps on
  /// disk but not in memory as well, read without loading them into the store. It takes no operation gate and writes
  /// nothing; its SQLite reads run on the read connection. It used to take the gate for its whole read and save a
  /// query-cache row, so a device's transcript read waited behind server applies that held the gate 4 to 7
  /// seconds at a time, and after a relaunch it found only the lines a stored result owned.
  @concurrent
  package func queryLocally(_ plan: InstantQueryPlan) async throws -> InstantQueryEmission {
    recordActorHop(.store)
    // The store's own index: rebuilding one from a sorted copy of the phone's 2,283 attributes was about 8 MB of each
    // 256-line history page (#1150).
    let attributeStore = await store.attributeStoreSnapshot()
    if let issue = TripleIndexes.validate(plan, attributes: attributeStore) {
      throw validationFailed(
        operation: "validate query",
        namespace: issue.namespace,
        path: issue.path,
        message: issue.message,
        recovery: issue.recovery
      )
    }
    let lookup = localLookupFilter(of: plan, attributes: attributeStore)
    // Merged with disk, the in-memory answer must hold every row that could fall in the plan's window.
    var memoryPlan = plan
    if lookup != nil, let offset = plan.offset, offset > 0 {
      memoryPlan.offset = nil
      memoryPlan.limit = plan.limit.map { $0 + offset }
    }
    let memory = try await firstLocalAnswer(memoryPlan)
    guard let lookup else { return memory }
    return try await mergingEntitiesOnDisk(
      into: memory,
      plan: plan,
      lookup: lookup,
      attributeStore: attributeStore
    )
  }

  /// The first answer of a local observation of `plan`, its deferred values hydrated; then the observation ends.
  private func firstLocalAnswer(
    _ plan: InstantQueryPlan,
    remotePageInfo: InstantQueryRemotePageInfo? = nil
  ) async throws -> InstantQueryEmission {
    let lease = await observe(plan, remotePageInfo: remotePageInfo, connectsToLiveTransport: false)
    var answers = lease.stream.makeAsyncIterator()
    let first = await answers.next()
    await lease.cancel()
    try Task.checkCancellation()
    guard let first else {
      // The observation ends without an answer only when its deferred values could not be read; that was reported.
      throw InstantError(
        code: .persistenceFailed,
        operation: "query locally",
        namespace: plan.namespace,
        message: "The local read of '\(plan.id)' ended without an answer: its deferred values could not be read.",
        recovery: "Inspect the local SQLite cache, then read again."
      )
    }
    if let error = first.error { throw error }
    return first
  }

  /// The attribute and value of `plan`'s first top-level `==` filter on a lookup attribute (#1006), when a merge with
  /// disk keeps the plan's meaning: no includes and no cursor.
  private func localLookupFilter(
    of plan: InstantQueryPlan,
    attributes: AttributeStore
  ) -> (attributeID: String, value: InstantValue)? {
    guard configuration.localLookup.isEnabled,
      plan.includes?.isEmpty ?? true,
      plan.after == nil, plan.before == nil, plan.first == nil, plan.last == nil
    else { return nil }
    for case let .equals(field, value) in Self.conjuncts(of: plan.filters) {
      guard let attribute = attributes.attribute(namespace: plan.namespace, name: field),
        configuration.localLookup.attributeIDs.contains(attribute.id)
      else { continue }
      return (attribute.id, value)
    }
    return nil
  }

  private static func conjuncts(of filters: [InstantQueryFilter]) -> [InstantQueryFilter] {
    filters.flatMap { filter -> [InstantQueryFilter] in
      if case let .and(nested) = filter { return conjuncts(of: nested) }
      return [filter]
    }
  }

  /// The entities among `diskOnly` that can fall in `plan`'s window (#1006). For a window smaller than them, they are
  /// ranked by only the facts the plan filters and orders by, and the full facts of the rest are never read: the
  /// recording screen reads a long recording's history 256 lines at a time.
  private func diskEntitiesThatCanRank(
    in plan: InstantQueryPlan,
    among diskOnly: Set<String>,
    reader: SQLiteReadConnection,
    attributes: AttributeStore
  ) async throws -> Set<String> {
    guard let limit = plan.limit else { return diskOnly }
    let window = limit + (plan.offset ?? 0)
    guard window < diskOnly.count, let ranking = Self.rankingAttributeIDs(of: plan, attributes: attributes) else {
      return diskOnly
    }
    var windowPlan = plan
    windowPlan.offset = nil
    windowPlan.limit = window
    windowPlan.selectedFields = nil
    let slim = TripleIndexes(
      triples: try await reader.facts(of: diskOnly, attributeIDs: ranking),
      attributes: attributes
    )
    return Set(slim.materializePage(windowPlan, attributes: attributes).values.map(\.id))
  }

  /// The attributes `plan`'s filters and order read, with the namespace's id; nil when one is not a plain field of the
  /// namespace (a link path, or the server's creation time), so the caller reads every fact.
  private static func rankingAttributeIDs(of plan: InstantQueryPlan, attributes: AttributeStore) -> Set<String>? {
    var fields: Set<String> = ["id"]
    func collect(_ filters: [InstantQueryFilter]) {
      for filter in filters {
        switch filter {
        case let .equals(field, _), let .notEquals(field, _), let .greaterThan(field, _),
          let .greaterThanOrEqual(field, _), let .lessThan(field, _), let .lessThanOrEqual(field, _),
          let .`in`(field, _), let .like(field, _), let .iLike(field, _), let .isNull(field), let .isNotNull(field):
          fields.insert(field)
        case let .and(nested), let .or(nested):
          collect(nested)
        }
      }
    }
    collect(plan.filters)
    if let order = plan.order {
      guard !order.isServerCreatedAt else { return nil }
      fields.insert(order.field)
    }
    var ids: Set<String> = []
    for field in fields {
      guard let attribute = attributes.attribute(namespace: plan.namespace, name: field) else { return nil }
      ids.insert(attribute.id)
    }
    return ids
  }

  /// `memory`, and the entities this device keeps on disk but not in memory that `lookup` selects, evaluated with `plan`
  /// together (#1006). The disk's entities, their deferred values with them, come from one read on the read connection
  /// and stay out of the store. A failed disk read leaves the in-memory answer, and says so.
  private func mergingEntitiesOnDisk(
    into memory: InstantQueryEmission,
    plan: InstantQueryPlan,
    lookup: (attributeID: String, value: InstantValue),
    attributeStore: AttributeStore
  ) async throws -> InstantQueryEmission {
    let reader = persistence.readConnection
    let onDisk: Set<String>
    let diskFacts: [InstantTriple]
    let diskOnly: Set<String>
    do {
      onDisk = try await reader.entityIDs(attributeID: lookup.attributeID, value: lookup.value)
      guard !onDisk.isEmpty else { return memory }
      recordActorHop(.store)
      diskOnly = onDisk.subtracting(await store.entityIDsWithFacts(among: onDisk))
      guard !diskOnly.isEmpty else { return memory }
      diskFacts = try await reader.facts(
        of: try await diskEntitiesThatCanRank(in: plan, among: diskOnly, reader: reader, attributes: attributeStore)
      )
    } catch {
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "query",
        event: "query.local-lookup-failed",
        message: "#1006 A local read could not read the entities this device keeps on disk; it answered from memory.",
        metadata: ["attributeID": lookup.attributeID, "namespace": plan.namespace],
        correlationID: plan.id
      )
      return memory
    }
    let deferredAttributeIDs = configuration.deferredValueResidency.attributeIDs
    recordActorHop(.store)
    let memoryFacts = await store.facts(of: Set(memory.values.map(\.id)))
    let view = TripleIndexes(
      triples: memoryFacts + diskFacts.filter { !deferredAttributeIDs.contains($0.attributeID) },
      attributes: attributeStore
    )
    let page = view.materializePage(plan, attributes: attributeStore)
    let inMemory = Dictionary(memory.values.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    let fromDisk = page.values.filter { inMemory[$0.id] == nil }
    let hydratedFromDisk = configuration.deferredValueResidency.hydrating(
      InstantQueryEmission(queryID: plan.id, sequence: memory.sequence, values: fromDisk),
      for: plan,
      with: diskFacts.filter { deferredAttributeIDs.contains($0.attributeID) },
      // Hydration reads only the deferred attributes, so they are all it needs of the schema (#1150).
      attributes: deferredAttributeIDs.sorted().compactMap { attributeStore.exactAttribute(id: $0) }
    )
    let onlyOnDisk = Dictionary(hydratedFromDisk.values.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
    InstantDiagnostics.shared.record(
      .debug,
      subsystem: "instant-swift-data-core",
      category: "query",
      event: "query.local-lookup-merged",
      message: "#1006 A local read answered with entities this device keeps on disk.",
      metadata: [
        "diskEntityCount": String(diskOnly.count),
        "memoryRowCount": String(memory.values.count),
        "namespace": plan.namespace,
        "rowCount": String(page.values.count),
      ],
      correlationID: plan.id
    )
    return InstantQueryEmission(
      queryID: plan.id,
      sequence: memory.sequence,
      values: page.values.compactMap { inMemory[$0.id] ?? onlyOnDisk[$0.id] },
      pageInfo: page.pageInfo
    )
  }

  @concurrent
  package func materializeLocalInfiniteQueryIdentity(
    _ plan: InstantQueryPlan
  ) async throws -> InstantQueryEmission {
    try await enterOperationGateUnlessCancelled(
      operation: "materialize local infinite query identity",
      priority: .interactive
    )
    do {
      let state = try await loadCompactStateSynchronizingStore()
      if let issue = TripleIndexes.validate(
        plan,
        attributes: AttributeStore(attributes: state.snapshot.store.attributes)
      ) {
        throw validationFailed(
          operation: "validate infinite query identity expansion",
          namespace: issue.namespace,
          path: issue.path,
          message: issue.message,
          recovery: issue.recovery
        )
      }
      recordActorHop(.store)
      let emission = await store.materializeEmission(plan)
      await leaveOperationGate()
      return emission
    } catch {
      await leaveOperationGate()
      throw error
    }
  }

  /// Loads `registrationKey`'s result back if a prune unloaded it when its query closed, before the query's first
  /// local answer (#1006). The caller holds the key's registration lease (``InstantLiveQueryRegistrations``), so the
  /// prune keeps the result while it loads, and does not hold the operation gate (#1131).
  ///
  /// Upstream `subscribeQuery` loads a closed query's stored result (`querySubs.waitForKeyToLoad`) and answers from it
  /// before the server does. Here the result owns its facts again, and its entities that left the store come back, so
  /// a reopened list, and every page of a paged one (its page info is stored with it), shows what it showed when it
  /// closed instead of waiting for the server, one round trip per page. The server's answer replaces it as for any
  /// stored result.
  ///
  /// The read and decode run on the read connection with no gate, and the rest in operation-gate holds of at most
  /// ``InstantRuntimeConfiguration/liveQueryResultReloadChunkTripleCount`` facts, so a write waits for one chunk. One
  /// registration used to hold the gate for all of it: 1,617 ms for the `$files` list's 75,640 facts in #1074's
  /// `server-apply` exercise (main ed161097, Mac mini, fixture v3), while every write and acknowledgement waited. Each
  /// chunk is a reload of some of the result's entities, as one taking the gate a moment later would make, and the
  /// query registers only once every chunk is in, so no server answer of it lands in between.
  ///
  /// - Parameter holdingOperationGate: The caller's own hold, which this reload then shares, every chunk in it: the
  ///   registration's check, under its hold, for a result a prune unloaded after the read before the gate found none.
  /// - Returns: Whether a closed result was found.
  @discardableResult
  private func reloadUnloadedLiveQueryResult(
    registrationKey: String,
    plan: InstantQueryPlan,
    holdingOperationGate: Bool = false
  ) async -> Bool {
    let started = ContinuousClock.now
    var holds: [Int] = []
    var found = false
    do {
      let read: InstantUnloadedLiveQueryResultRead
      let readMilliseconds: Int
      if holdingOperationGate {
        // One indexed lookup when nothing is unloaded, the store's own connection's view under the gate.
        recordActorHop(.persistence)
        guard let stored = try await persistence.unloadedLiveQueryResult(key: registrationKey) else { return false }
        read = stored
        readMilliseconds = 0
      } else {
        guard let stored = try await readUnloadedLiveQueryResult(key: registrationKey, plan: plan) else { return false }
        read = stored.0
        readMilliseconds = stored.1
      }
      found = true
      await configuration.onUnloadedLiveQueryResultReadForTesting?(registrationKey)

      // The row comes back first; it writes no store facts.
      if !holdingOperationGate {
        try await enterOperationGateUnlessCancelled(operation: "reload closed query result", priority: .interactive)
        operationGate.markHolderWrites([])
      }
      var holdStarted = ContinuousClock.now
      let begun: InstantUnloadedLiveQueryResultReloadStart?
      do {
        recordActorHop(.persistence)
        begun = try await persistence.beginUnloadedLiveQueryResultReload(read)
      } catch {
        if !holdingOperationGate { await leaveOperationGate() }
        throw error
      }
      if !holdingOperationGate { await leaveOperationGate() }
      holds.append(InstantServerApplyGateTimeline.milliseconds(from: holdStarted, to: .now))
      guard let begun else { return true }

      let chunks = Self.reloadChunks(
        of: begun.result.triples,
        maximumTripleCount: configuration.liveQueryResultReloadChunkTripleCount
      )
      var restoredFromResult = 0
      var restoredFromSQLite = 0
      var stoppedEarly = false
      for (index, entityTriples) in chunks.enumerated() {
        if !holdingOperationGate {
          try await enterOperationGateUnlessCancelled(operation: "reload closed query result", priority: .interactive)
        }
        holdStarted = ContinuousClock.now
        var publication: InstantStorePublicationTicket?
        do {
          recordActorHop(.store)
          let residentEntityIDs = await store.entityIDsWithFacts(among: Set(entityTriples.keys))
          // #1006: a read made without the gate waits for this hold only when it read an entity the chunk brings back.
          operationGate.markHolderWrites(Set(entityTriples.keys).subtracting(residentEntityIDs))
          let ownedFacts = entityTriples.values.joined().filter {
            begun.unownedFacts.isEmpty || !begun.unownedFacts.contains(InstantLiveTripleIdentity($0))
          }
          recordActorHop(.persistence)
          guard
            let chunk = try await persistence.reloadUnloadedLiveQueryResultChunk(
              key: registrationKey,
              rowTripleCount: begun.rowTripleCount,
              rowUpdatedAtMilliseconds: begun.rowUpdatedAtMilliseconds,
              entityTriples: entityTriples,
              ownedFacts: ownedFacts,
              residentEntityIDs: residentEntityIDs,
              ownsItsFacts: begun.ownsItsFacts
            )
          else {
            stoppedEarly = true
            if !holdingOperationGate { await leaveOperationGate() }
            break
          }
          if !chunk.restoredTriples.isEmpty {
            recordActorHop(.store)
            let prepared = try await store.prepareCurrent(
              InstantStoreTransaction(
                id: "reload-\(configuration.makeID())",
                operations: chunk.restoredTriples.map(InstantTripleOperation.insert)
              )
            )
            if holdingOperationGate {
              _ = await store.commitAndPublish(prepared)
            } else {
              // Observers refresh after the hold, as a server apply's do (#473).
              publication = await store.commitDeferringPublication(prepared).publication
            }
          }
          if chunk.storeChanged {
            installedStoreRevisions.install(storeRevision: chunk.storeRevision, attributeRevision: chunk.attributeRevision)
          }
          restoredFromResult += chunk.restoredFromResultEntityCount
          restoredFromSQLite += chunk.restoredFromSQLiteEntityCount
        } catch {
          if !holdingOperationGate { await leaveOperationGate() }
          if let publication {
            recordActorHop(.store)
            _ = await store.publishCommittedChanges(publication)
          }
          throw error
        }
        if !holdingOperationGate { await leaveOperationGate() }
        holds.append(InstantServerApplyGateTimeline.milliseconds(from: holdStarted, to: .now))
        if let publication {
          recordActorHop(.store)
          _ = await store.publishCommittedChanges(publication)
        }
        await configuration.onUnloadedLiveQueryResultReloadChunkForTesting?(registrationKey, index + 1)
      }
      // A reload a server answer stopped leaves the answer's page info, which its apply recorded.
      if !stoppedEarly { await liveQueryResultState.record(begun.result) }
      InstantDiagnostics.shared.record(
        .info,
        subsystem: "instant-swift-data-core",
        category: "query",
        event: "live-query-result.reloaded",
        message: "#1006 Loaded a closed query's stored result back for its new subscription.",
        metadata: [
          "elapsedMilliseconds": String(InstantServerApplyGateTimeline.milliseconds(from: started, to: .now)),
          // #1131: the read runs with no gate; the rest in `gateHoldCount` holds, the longest `longestGateHoldMilliseconds`.
          "readMilliseconds": String(readMilliseconds),
          "gateHoldCount": String(holds.count),
          "longestGateHoldMilliseconds": String(holds.max() ?? 0),
          "totalGateHoldMilliseconds": String(holds.reduce(0, +)),
          "readAgain": String(begun.readAgain),
          "stoppedEarly": String(stoppedEarly),
          "inRegistrationHold": String(holdingOperationGate),
          "namespace": plan.namespace,
          "registrationKey": registrationKey,
          "restoredFromResultEntityCount": String(restoredFromResult),
          "restoredFromSQLiteEntityCount": String(restoredFromSQLite),
          "tripleCount": String(begun.result.triples.count),
        ],
        correlationID: plan.id
      )
    } catch is CancellationError {
      // A chunk not yet in stays out; the result is a stored result no open query holds, which the next prune unloads.
      return found
    } catch {
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "query",
        event: "live-query-result.reload-failed",
        message: "#1006 Could not load a closed query's stored result back; the query waits for the server.",
        metadata: ["namespace": plan.namespace, "registrationKey": registrationKey],
        correlationID: plan.id
      )
    }
    return found
  }

  /// `key`'s closed stored result, decoded, and how long the read took: on the read connection (#1131), or on the
  /// store's own connection when that one cannot read. Neither takes the operation gate.
  private func readUnloadedLiveQueryResult(
    key: String,
    plan: InstantQueryPlan
  ) async throws -> (InstantUnloadedLiveQueryResultRead, Int)? {
    let started = ContinuousClock.now
    let read: InstantUnloadedLiveQueryResultRead?
    do {
      read = try await persistence.readConnection.unloadedLiveQueryResult(key: key)
    } catch {
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "query",
        event: "query.local-read-connection-failed",
        message: "#1131 The local read connection could not read a closed query's stored result; reading it on the store.",
        metadata: ["namespace": plan.namespace, "registrationKey": key],
        correlationID: plan.id
      )
      recordActorHop(.persistence)
      read = try await persistence.unloadedLiveQueryResult(key: key)
    }
    return read.map { ($0, InstantServerApplyGateTimeline.milliseconds(from: started, to: .now)) }
  }

  /// `triples` grouped by entity into chunks of about `maximumTripleCount` facts, an entity never split (#1131).
  private static func reloadChunks(
    of triples: [InstantTriple],
    maximumTripleCount: Int
  ) -> [[String: [InstantTriple]]] {
    var chunks: [[String: [InstantTriple]]] = []
    var chunk: [String: [InstantTriple]] = [:]
    var chunkTripleCount = 0
    for (entityID, entityTriples) in Dictionary(grouping: triples, by: \.entityID).sorted(by: { $0.key < $1.key }) {
      if !chunk.isEmpty, chunkTripleCount + entityTriples.count > max(1, maximumTripleCount) {
        chunks.append(chunk)
        chunk = [:]
        chunkTripleCount = 0
      }
      chunk[entityID] = entityTriples
      chunkTripleCount += entityTriples.count
    }
    if !chunk.isEmpty { chunks.append(chunk) }
    return chunks
  }

  private func liveQueryPageInfo(for registrationKey: String) async -> InstantQueryPageInfo? {
    if let pageInfo = await liveQueryResultState.pageInfo(for: registrationKey) {
      return pageInfo
    }
    do {
      recordActorHop(.persistence)
      guard let result = try await persistence.liveQueryResult(key: registrationKey) else {
        return nil
      }
      await liveQueryResultState.record(result)
      return result.pageInfo
    } catch {
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "query",
        event: "live-query-result.load-failed",
        message: "Could not load the persisted live query result.",
        metadata: ["registrationKey": registrationKey]
      )
      return nil
    }
  }

  /// A one-shot read's answer from this device's store (#1134): a local observation's first answer, as the local
  /// reader's (#1006), without the operation gate; then its query-cache row.
  ///
  /// It held the gate through the state load, the emission, its hydration and the cache write: 58 holds and about 1 s of
  /// gate a minute in #1074's recording exercise, 1.2 s holds on a phone (build 121), and each write queued behind them.
  /// It answers without the gate while SQLite's store and attribute revisions are the ones the store has installed, so
  /// no other connection's write waits to be adopted; a write of this process that is between its save and its install
  /// it waits out first, without taking the gate. Otherwise, and for a closed connection's error, it reads under the
  /// gate as before. The cache row is tagged with those revisions, and the save's revision check skips it when a write
  /// landed meanwhile: a writer saves SQLite before it commits the store, so a row whose revisions still match pairs
  /// with its answer.
  private func materializeLocalQueryOnce(
    _ plan: InstantQueryPlan,
    enforcesConnectionFreshness: Bool = true,
    remotePageInfo: InstantQueryRemotePageInfo? = nil
  ) async throws
    -> InstantQueryEmission
  {
    var installed = installedStoreRevisions.snapshot()
    // SQLite's revisions and, when a closed connection must refuse this read, the stored connection state, in one
    // persistence turn (#403).
    let readsConnectionState = enforcesConnectionFreshness && !configuration.isLocalOnly
    let connectionStateKey = connectionStateMetadataKey
    let read = try await withPersistence { persistence in
      (
        revisions: try persistence.currentStoreAndAttributeRevisions(),
        connectionState: readsConnectionState
          ? try persistence.loadMetadataValue(key: connectionStateKey).flatMap(InstantConnectionState.init(rawValue:))
            ?? .opened
          : nil
      )
    }
    var persisted = read.revisions
    let storedConnectionState = read.connectionState
    if persisted.store != installed.store || persisted.attributes != installed.attributes {
      await configuration.onOneShotReadFoundSQLiteAheadForTesting?()
      // A write of this process between its SQLite save and its install holds the gate: wait for it to leave, without
      // taking the gate, and look again. Another connection's write still needs the gated read that adopts it.
      if storedConnectionState != .closed, operationGate.isHeldSnapshot {
        recordActorHop(.operationGate)
        await operationGate.waitForRelease()
        installed = installedStoreRevisions.snapshot()
        recordActorHop(.persistence)
        persisted = try await persistence.currentStoreAndAttributeRevisions()
      }
    }
    guard persisted.store == installed.store, persisted.attributes == installed.attributes,
      storedConnectionState != .closed
    else {
      return try await materializeLocalQueryOnceUnderTheGate(
        plan,
        enforcesConnectionFreshness: enforcesConnectionFreshness,
        remotePageInfo: remotePageInfo
      )
    }
    recordActorHop(.store)
    let attributeStore = await store.attributeStoreSnapshot()
    if let issue = TripleIndexes.validate(plan, attributes: attributeStore) {
      throw validationFailed(
        operation: "validate query",
        namespace: issue.namespace,
        path: issue.path,
        message: issue.message,
        recovery: issue.recovery
      )
    }
    let emission = try await firstLocalAnswer(plan, remotePageInfo: remotePageInfo)
    let didSave = try await saveQueryCacheAnswer(
      InstantCachedQuery(
        queryID: plan.id,
        plan: plan,
        emission: emission,
        updatedAt: configuration.now(),
        storeRevision: installed.store,
        attributeRevision: installed.attributes
      ),
      expectedStoreRevision: installed.store,
      expectedAttributeRevision: installed.attributes
    )
    if didSave,
      queryCachePruningCadence.shouldPrune(
        afterSuccessfulWriteWithInterval: configuration.queryCachePruningWriteInterval
      )
    {
      await pruneQueryCache(preserving: plan.cacheKey)
    }
    return emission
  }

  /// A one-shot read's answer under the operation gate, as every one-shot read was before #1134: for a closed
  /// connection's error with its stored result, and when SQLite is ahead of the store, so another connection's writes
  /// are adopted first (or a write here is between its save and its install, which the gate waits out).
  private func materializeLocalQueryOnceUnderTheGate(
    _ plan: InstantQueryPlan,
    enforcesConnectionFreshness: Bool = true,
    remotePageInfo: InstantQueryRemotePageInfo? = nil
  ) async throws
    -> InstantQueryEmission
  {
    await enterOperationGate(priority: .interactive, writes: [])
    do {
      for _ in 0..<5 {
        // The state and, when a closed connection must refuse this query, the stored connection state, in one
        // persistence turn (#403).
        let readsConnectionState = enforcesConnectionFreshness && !configuration.isLocalOnly
        let connectionStateKey = connectionStateMetadataKey
        let (state, storedConnectionState) = try await loadCompactStateSynchronizingStore {
          (persistence, _) -> InstantConnectionState? in
          guard readsConnectionState else { return nil }
          return try persistence.loadMetadataValue(key: connectionStateKey)
            .flatMap(InstantConnectionState.init(rawValue:))
            ?? .opened
        }
        if let issue = TripleIndexes.validate(
          plan,
          attributes: AttributeStore(attributes: state.snapshot.store.attributes)
        ) {
          throw validationFailed(
            operation: "validate query",
            namespace: issue.namespace,
            path: issue.path,
            message: issue.message,
            recovery: issue.recovery
          )
        }
        if storedConnectionState == .closed {
          recordActorHop(.persistence)
          let cachedQuery = try await persistence.cachedQuery(cacheKey: plan.cacheKey)
          if let issue = TripleIndexes.validate(
            plan,
            attributes: AttributeStore(attributes: state.snapshot.store.attributes)
          ) {
            throw validationFailed(
              operation: "validate query",
              namespace: issue.namespace,
              path: issue.path,
              message: issue.message,
              recovery: issue.recovery
            )
          }
          let freshCachedQuery = await freshCachedQueryForClosedQuery(
            cachedQuery,
            plan: plan,
            state: state
          )
          throw InstantError(
            code: .networkFailed,
            operation: "queryOnce",
            namespace: plan.namespace,
            message: "Cannot run query '\(plan.id)' while the Instant connection is closed.",
            recovery:
              "Call connect() or run 'instant-swift-data connection connect' before querying again.",
            cachedQuery: freshCachedQuery
          )
        }
        recordActorHop(.store)
        let localEmission = await store.materializeEmission(
          plan,
          remotePageInfo: remotePageInfo
        )
        let emission = try await hydrateDeferredValues(
          in: localEmission,
          plan: plan,
          attributes: state.snapshot.store.attributes
        )
        let didSave = try await saveQueryCacheAnswer(
          InstantCachedQuery(
            queryID: plan.id,
            plan: plan,
            emission: emission,
            updatedAt: configuration.now(),
            storeRevision: state.storeRevision,
            attributeRevision: state.attributeRevision
          ),
          expectedStoreRevision: state.storeRevision,
          expectedAttributeRevision: state.attributeRevision
        )
        if didSave {
          if queryCachePruningCadence.shouldPrune(
            afterSuccessfulWriteWithInterval: configuration.queryCachePruningWriteInterval
          ) {
            await pruneQueryCache(preserving: plan.cacheKey)
          }
          await leaveOperationGate()
          return emission
        }
      }

      throw queryCacheChangedDuringMaterialization(plan)
    } catch {
      await leaveOperationGate()
      throw error
    }
  }

  /// Leaves a one-shot read's answer as its query's cached row while the store's revisions are still the expected
  /// ones, and returns whether it did (#1498).
  ///
  /// The answer's digest is computed here, on the reader's task. When the row already holds the answer, one persistence
  /// turn updates the row's time, revisions and sequence, and nothing is encoded; otherwise the answer is encoded here
  /// too and written whole in a second turn. Every read used to encode its whole answer on the persistence actor, where
  /// each write's turn waited behind it: 431 of queryOnce's 795 ms of CPU a minute in the #1482 audit's sample of the
  /// recording exercise, for 60 reads of one unchanged page.
  private func saveQueryCacheAnswer(
    _ entry: InstantCachedQuery,
    expectedStoreRevision: Int64,
    expectedAttributeRevision: Int64
  ) async throws -> Bool {
    let digest = InstantQueryAnswerDigest(entry.emission)
    recordActorHop(.persistence)
    switch try await persistence.confirmQueryCacheAnswer(
      entry,
      digest: digest,
      expectedStoreRevision: expectedStoreRevision,
      expectedAttributeRevision: expectedAttributeRevision
    ) {
    case .confirmed:
      return true
    case .stale:
      return false
    case .absent:
      let json = try persistence.encodedQueryCacheAnswer(entry)
      recordActorHop(.persistence)
      return try await persistence.saveQueryCache(
        entry,
        encodedJSON: json,
        digest: digest,
        expectedStoreRevision: expectedStoreRevision,
        expectedAttributeRevision: expectedAttributeRevision
      )
    }
  }

  private func pruneQueryCache(preserving cacheKey: String) async {
    recordActorHop(.store)
    var preservedCacheKeys = await store.activeQueryCacheKeys()
    preservedCacheKeys.insert(cacheKey)
    do {
      recordActorHop(.persistence)
      let result = try await persistence.pruneQueryCache(
        policy: configuration.queryCachePruningPolicy,
        now: configuration.now(),
        preservingCacheKeys: preservedCacheKeys
      )
      guard !result.removedCacheKeys.isEmpty else { return }
      InstantDiagnostics.shared.record(
        .debug,
        subsystem: "instant-swift-data-core",
        category: "query",
        event: "query-cache.pruned",
        message: "Pruned unloaded persisted query results after materialization.",
        metadata: [
          "preservedCount": String(preservedCacheKeys.count),
          "remainingCount": String(result.remainingEntryCount),
          "removedCount": String(result.removedCacheKeys.count),
        ],
        correlationID: cacheKey
      )
    } catch {
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "query",
        event: "query-cache.prune-failed",
        message: "Could not prune persisted query results after materialization.",
        metadata: ["preservedCount": String(preservedCacheKeys.count)],
        correlationID: cacheKey
      )
    }
  }

  /// Waits until the cadence prune the last refreshes asked for has finished (#1129).
  package func cadencePruneSettledForTesting() async {
    await cadencePruneOwner.runningHandle().wait()
  }

  /// Starts the cadence prune in a task of its own, or, when one runs, has it prune once more when it ends (#1129).
  ///
  /// Upstream `Reactor.js` collects unused query results lazily, at idle (`PersistedObject`'s garbage collection),
  /// never inside `_handleReceive`. The task runs at utility priority; each batch still queues for the operation gate
  /// behind every write and read, at background priority.
  private func requestCadencePrune() {
    recordActorHop(.task)
    _ = cadencePruneOwner.start(priority: .utility, restartIfRunning: true) { [weak self] in
      guard let self else { return }
      do {
        _ = try await self.pruneLiveQueryResults(
          policy: self.configuration.liveQueryResultPruningPolicy,
          now: self.configuration.now()
        )
      } catch is CancellationError {
        return
      } catch {
        InstantDiagnostics.shared.record(
          error: error,
          subsystem: "instant-swift-data-core",
          category: "query",
          event: "live-query-results.prune-failed",
          message: "Could not prune unloaded persisted live query results."
        )
      }
    }
  }

  /// Waits until the residency sweep the last writes asked for has finished (#1145).
  package func residencySweepSettledForTesting() async {
    await residencySweepOwner.runningHandle().wait()
  }

  /// Starts a residency sweep in a task of its own at background priority (#1145). One already running leaves the
  /// candidates recorded since for the next.
  ///
  /// The sweep records no actor hops: it is background maintenance, and the foreground paths' hop counts (the benchmarks
  /// assert them exactly) would depend on when a sweep ran. What it did is its result and its diagnostics event.
  private func requestResidencySweep() {
    _ = residencySweepOwner.start(priority: .background) { [weak self] in
      guard let self else { return }
      do {
        _ = try await self.sweepResidentEntities()
      } catch is CancellationError {
        return
      } catch {
        InstantDiagnostics.shared.record(
          error: error,
          subsystem: "instant-swift-data-core",
          category: "store",
          event: "residency-sweep.failed",
          message: "Could not release rows no stored result owns from memory."
        )
      }
    }
  }

  /// Releases from memory the candidates no stored result owns, no outbox row touches and no observer shows (#1145), at
  /// most 500 entities a hold of the server-apply and operation gates, at background priority. Their rows stay on disk,
  /// where a local read finds them (#1006) and a write reads them before it prepares (#1165), as after a relaunch.
  ///
  /// The candidates are read once without a gate, so a sweep that finds nothing to release takes none; each batch reads
  /// its own again under the gates. A batch holds both, as a prune batch does: a server apply installs the store it
  /// prepared from its seed, so one in flight across a release would bring the released entities back. A prune releasing
  /// a result drops an entity's rows only while memory holds it (#1129), so no batch runs while one does or a released
  /// result waits; the candidates wait for the next sweep.
  @discardableResult
  func sweepResidentEntities() async throws -> InstantResidencySweepResult {
    var result = InstantResidencySweepResult()
    var candidates = residencySweep.takeCandidates().union(await persistence.takeOwnershipReleasedEntityIDs())
    guard !candidates.isEmpty else { return result }
    var kept: Set<String> = []
    // A cancelled or deferred sweep leaves what it did not decide for the next one.
    defer { residencySweep.keep(kept.union(candidates)) }
    // #1319: inside an activity that keeps the process running; it stops before a batch once the system is about to
    // suspend the process, so no gate is held across a suspension.
    let activity = configuration.maintenanceActivity.begin("residency sweep")
    defer { activity.end() }
    guard cadencePruneOwner.isIdle, let preview = try await persistence.residencySweepDecision(for: candidates) else {
      result.deferredForPrune = true
      result.keptEntityCount = candidates.count
      return result
    }
    // An owned candidate leaves until a save stops owning it; a pending one waits for the server's proof.
    kept.formUnion(preview.pending)
    candidates = preview.releasable
    while !candidates.isEmpty, !activity.isExpired {
      try Task.checkCancellation()
      let batch = Set(candidates.prefix(Self.residencySweepBatchEntityCount))
      try await serverApplyGate.enterUnlessCancelled(operation: "residency sweep", priority: .background)
      do {
        try await operationGate.enterUnlessCancelled(operation: "residency sweep", priority: .background, writes: [])
      } catch {
        await serverApplyGate.leave()
        throw error
      }
      let decision: InstantResidencySweepDecision?
      var released: (entityCount: Int, factCount: Int, shown: Set<String>) = (0, 0, [])
      do {
        if cadencePruneOwner.isIdle, !activity.isExpired {
          decision = try await persistence.residencySweepDecision(for: batch)
        } else {
          decision = nil
        }
        if let decision, !decision.releasable.isEmpty {
          released = await store.releaseEntitiesNoObserverShows(decision.releasable)
        }
      } catch {
        await operationGate.leave()
        await serverApplyGate.leave()
        throw error
      }
      await operationGate.leave()
      await serverApplyGate.leave()
      guard let decision else {
        result.deferredForPrune = true
        break
      }
      candidates.subtract(batch)
      kept.formUnion(decision.pending)
      kept.formUnion(released.shown)
      result.releasedEntityCount += released.entityCount
      result.releasedFactCount += released.factCount
      result.batchCount += 1
    }
    result.keptEntityCount = kept.count + candidates.count
    if result.releasedEntityCount > 0 {
      InstantDiagnostics.shared.record(
        .debug,
        subsystem: "instant-swift-data-core",
        category: "store",
        event: "residency-sweep.released",
        message: "Released rows no stored result owns, no write waits on and no observer shows from memory.",
        metadata: [
          "releasedEntityCount": String(result.releasedEntityCount),
          "releasedFactCount": String(result.releasedFactCount),
          "keptEntityCount": String(result.keptEntityCount),
          "batchCount": String(result.batchCount),
        ]
      )
    }
    return result
  }

  /// Removes the results the policy selects in bounded batches, releasing the operation gate between them, so a local
  /// write waits for one batch rather than the whole prune (#303, item 6).
  ///
  /// In the experiment's large-store drop, the first prune after 24 detail queries ended held the gate 5.8-13.2 s
  /// while the store fell from about 60,000 triples to 3,000, and the transact behind it was that lane's slowest local
  /// write in 7 of 8 lanes. Each batch re-reads the active queries and checks ownership under the gate, so a query that
  /// becomes active between batches keeps its result. Facts that a batch released but kept, because their entity had
  /// facts a later batch releases, are carried into that batch, so whole-entity removal (#259) is the same as one
  /// prune's. Upstream `Reactor.js` collects unused query results lazily (`PersistedObject`'s garbage collection at
  /// idle); Swift prunes on its write cadence, so it bounds each hold instead.
  ///
  /// A batch costs in proportion to what it drops, not to the store (#654): see
  /// ``pruneLiveQueryResultsBatch(policy:now:preservingQueryKeys:maximumRemovedTripleCount:carriedReleasedIdentities:)``.
  func pruneLiveQueryResults(
    policy: InstantLiveQueryResultPruningPolicy,
    now: InstantTimestamp
  ) async throws -> InstantLiveQueryResultPruningResult {
    // #1319: the prune works inside an activity that keeps the process running, and stops before its next batch when
    // the system is about to suspend the process or refused it the time. A device's batch held the operation gate from
    // 3 s after the app left the front until it ran again 37 minutes later, and an outbox release waited behind it.
    let activity = configuration.maintenanceActivity.begin("prune live query results")
    defer { activity.end() }
    var carried: Set<InstantLiveTripleIdentity> = []
    var removedQueryKeys: [String] = []
    var unloadedQueryKeys: [String] = []
    var removedOrphanedTripleCount = 0
    var lastRemoval: InstantLiveQueryResultPruneBatchApplication?
    var batchCount = 0
    // #1129: a closed result larger than a batch is released over later batches, each checking the next whole entities
    // of its released row's ownership rows; a released row is checked before another result is removed.
    let chunkTripleCount = configuration.liveQueryResultPruneBatchTripleCount ?? Int.max
    func recordStopForSuspension(holdingGates: Bool) {
      InstantDiagnostics.shared.record(
        .notice,
        subsystem: "instant-swift-data-core",
        category: "query",
        event: "live-query-results.prune-stopped-for-suspension",
        message: "Stopped pruning live query results between batches: the system is about to suspend the process.",
        metadata: [
          "batchCount": String(batchCount),
          "removedCount": String(removedQueryKeys.count),
          "gaveBackGates": String(holdingGates),
        ]
      )
    }
    while true {
      if activity.isExpired {
        recordStopForSuspension(holdingGates: false)
        break
      }
      batchCount += 1
      recordActorHop(.persistence)
      let releasing = (try? await persistence.hasReleasedLiveQueryResult()) ?? false
      let predecoded = releasing ? [:] : await predecodedPruneResults(policy: policy, now: now)
      // #1129: a batch holds the server-apply gate too, at background priority, so none commits inside a frame's apply.
      // One that did, between the apply's seed and its plan, made the frame plan again behind the next batch: the refresh
      // queued behind the cadence prune applied after 217.81 ms against 44.22 ms in #1074's `prune-inline` exercise.
      // Lock order is server apply, then operation. A close cancels the wait: the batches left wait for the next prune.
      do {
        try await serverApplyGate.enterUnlessCancelled(operation: "prune live query results", priority: .background)
      } catch {
        break
      }
      await enterOperationGate(priority: .background, writes: [])
      await configuration.onLiveQueryResultPruneBatchHoldsOperationGateForTesting?()
      // #1319: the system's notice can come while the batch waits for its gates; then it gives them back unworked. A
      // device's batch held the server-apply gate 86 minutes across a suspension that began as its background time ran
      // out.
      if activity.isExpired {
        await leaveOperationGate()
        await serverApplyGate.leave()
        recordStopForSuspension(holdingGates: true)
        break
      }
      let application: InstantLiveQueryResultPruneBatchApplication
      var checkedReleasedChunk = false
      // #1129: each phase names itself in both gates' reports and is timed. A Mac's batches held the server-apply gate
      // 4.5-13.1 s each at 1,000 facts on 2026-11-04, and the reports said only "prune live query results".
      let phases = InstantPruneBatchPhases(gates: [serverApplyGate, operationGate])
      let timing: InstantPruneBatchTiming
      do {
        phases.begin("find released row")
        recordActorHop(.persistence)
        if let chunk = try await persistence.nextReleasedLiveQueryResultChunk(maximumTripleCount: chunkTripleCount) {
          application = try await pruneReleasedLiveQueryResultChunk(
            chunk,
            carriedReleasedIdentities: carried,
            phases: phases
          )
          checkedReleasedChunk = true
        } else {
          application = try await performPruneLiveQueryResults(
            policy: policy,
            now: now,
            carriedReleasedIdentities: carried,
            predecoded: predecoded,
            phases: phases
          )
          lastRemoval = application
        }
        timing = phases.finish()
        await leaveOperationGate()
        await serverApplyGate.leave()
      } catch {
        await leaveOperationGate()
        await serverApplyGate.leave()
        throw error
      }
      await reportPruneBatch(timing, application: application, kind: checkedReleasedChunk ? "released-row" : "results")
      removedQueryKeys.append(contentsOf: application.result.removedQueryKeys)
      unloadedQueryKeys.append(contentsOf: application.result.unloadedQueryKeys)
      removedOrphanedTripleCount += application.result.removedOrphanedTripleCount
      carried = application.retainedReleasedIdentities
      await configuration.onLiveQueryResultPruneBatchFinishedForTesting?(
        application.result.removedQueryKeys.count
      )
      // A close cancels the cadence prune's task: the batches left wait for the next prune (#1129). A released row is
      // its own record, so one left here is checked by the next prune, or whole when the store opens again.
      if Task.isCancelled { break }
      if checkedReleasedChunk || application.leftReleasedRows {
        await Task.yield()
        continue
      }
      // #1500: a batch that only unloaded closed results within its budget leaves the rest to the next one.
      guard let lastRemoval, lastRemoval.hasMoreToRemove,
        !lastRemoval.result.removedQueryKeys.isEmpty || !lastRemoval.result.unloadedQueryKeys.isEmpty
      else { break }
      await Task.yield()
    }
    return InstantLiveQueryResultPruningResult(
      removedQueryKeys: removedQueryKeys,
      remainingQueryKeys: lastRemoval?.result.remainingQueryKeys ?? [],
      removedOrphanedTripleCount: removedOrphanedTripleCount,
      remainingEntryCount: lastRemoval?.result.remainingEntryCount ?? 0,
      remainingTripleCount: lastRemoval?.result.remainingTripleCount ?? 0,
      unloadedQueryKeys: unloadedQueryKeys
    )
  }

  /// One prune batch's phases (#1129): a notice when it held its gates `liveQueryResultPruneSlowBatchMilliseconds` or
  /// longer, so a device's slow batch names the phase that grew with its counts beside it; nothing otherwise, since a
  /// device prunes on its write cadence.
  private func reportPruneBatch(
    _ timing: InstantPruneBatchTiming,
    application: InstantLiveQueryResultPruneBatchApplication,
    kind: String
  ) async {
    if timing.heldMilliseconds >= configuration.liveQueryResultPruneSlowBatchMilliseconds {
      InstantDiagnostics.shared.record(
        .notice,
        subsystem: "instant-swift-data-core",
        category: "query",
        event: "live-query-results.prune-batch-slow",
        message:
          "A prune batch held the server-apply and operation gates \(timing.heldMilliseconds) ms: "
          + "\(timing.phasesDescription).",
        metadata: [
          "appID": configuration.appID,
          "kind": kind,
          "heldMilliseconds": String(timing.heldMilliseconds),
          "phases": timing.phasesDescription,
          "slowestPhase": timing.slowestPhase?.name ?? "",
          "removedResultCount": String(application.result.removedQueryKeys.count),
          "unloadedResultCount": String(application.result.unloadedQueryKeys.count),
          "removedFactCount": String(application.removedFacts.count),
          "removedOrphanedTripleCount": String(application.result.removedOrphanedTripleCount),
          "remainingTripleCount": String(application.result.remainingTripleCount),
          "releasedRowLeft": String(application.leftReleasedRows),
        ]
      )
    }
    await configuration.onLiveQueryResultPruneBatchTimedForTesting?(timing)
  }

  /// The stored results the next prune batch will likely remove and decode, read and decoded on the read connection with
  /// no gate (#1129): the batch chooses again under the gate and uses these while their rows are the ones read, so its
  /// hold no longer decodes them. Empty when anything fails: the batch then decodes under the gate, as before.
  private func predecodedPruneResults(
    policy: InstantLiveQueryResultPruningPolicy,
    now: InstantTimestamp
  ) async -> [String: InstantUnloadedLiveQueryResultRead] {
    let activeQueryKeys = await liveSession.activeQueryKeys().union(liveQueryRegistrations.keys)
    do {
      recordActorHop(.persistence)
      let keys = try await persistence.liveQueryResultPruneCandidates(
        policy: policy,
        now: now,
        preservingQueryKeys: activeQueryKeys,
        maximumRemovedTripleCount: configuration.liveQueryResultPruneBatchTripleCount
      )
      guard !keys.isEmpty else { return [:] }
      return try await persistence.readConnection.storedLiveQueryResults(keys: keys)
    } catch {
      return [:]
    }
  }

  /// One prune batch that checks the next whole entities of a released result's ownership rows (#1129): their rows go,
  /// and the facts no stored result owns any more go too, whole entities only, as the batch that removed their result
  /// would have dropped them. The caller holds the operation gate.
  private func pruneReleasedLiveQueryResultChunk(
    _ chunk: InstantReleasedLiveQueryResultChunk,
    carriedReleasedIdentities: Set<InstantLiveTripleIdentity>,
    phases: InstantPruneBatchPhases? = nil
  ) async throws -> InstantLiveQueryResultPruneBatchApplication {
    // #1319: an entity an earlier batch kept is checked again only here, where a fact of it is released again: its
    // decision cannot change in a batch that releases none of its facts. Every carried entity was read in every batch.
    let (touched, untouched) = Self.partition(carriedReleasedIdentities, touching: chunk.entityIDs)
    phases?.begin("residency")
    recordActorHop(.store)
    let residency = await store.pruneResidency(of: chunk.releasedIdentities.union(touched))
    // #1133: from SQLite's delete to the store's retraction, the batch writes only these entities' facts, which no open
    // query holds, so a hydration that read others need not wait for it.
    operationGate.markHolderWrites(chunk.entityIDs)
    phases?.begin("apply")
    recordActorHop(.persistence)
    var application = try await persistence.applyReleasedLiveQueryResultChunk(
      chunk,
      carriedReleasedIdentities: touched,
      residency: residency
    )
    application.retainedReleasedIdentities.formUnion(untouched)
    if !application.removedFacts.isEmpty {
      phases?.begin("retract")
      recordActorHop(.store)
      await store.retractFactsReleasedByPrune(application.removedFacts)
      installedStoreRevisions.install(
        storeRevision: application.storeRevision,
        attributeRevision: application.attributeRevision
      )
    } else {
      installStoreRevisionOfAPruneThatRemovedOnlyDiskFacts(application)
    }
    operationGate.markHolderWrites([])
    InstantDiagnostics.shared.record(
      .debug,
      subsystem: "instant-swift-data-core",
      category: "query",
      event: "live-query-results.pruned",
      message: "Checked the facts a released result's next ownership rows held, dropping those no stored result owns.",
      metadata: [
        "removedCount": "0",
        "checkedEntityCount": String(chunk.entityIDs.count),
        "removedOrphanedTripleCount": String(application.result.removedOrphanedTripleCount),
        "releasedRowLeft": String(application.leftReleasedRows),
      ]
    )
    return application
  }

  /// Installs the store revision a prune batch moved without retracting anything from memory (#2209): it deleted only
  /// facts of entities memory had already let go (#1500), which the store counts and announces by moving its revision.
  /// Memory held none of them, so when it was at the revision the batch applied at, it matches the disk the batch left.
  /// Left uninstalled, the next local write found memory behind SQLite and reloaded every resident fact and rebuilt the
  /// hot store's indexes: 0.5-1 s inside a save on a phone, after up to 186 prunes in two hours. When memory was behind
  /// already, it stays behind, and the next read reloads as before. The caller holds the operation gate.
  private func installStoreRevisionOfAPruneThatRemovedOnlyDiskFacts(
    _ application: InstantLiveQueryResultPruneBatchApplication
  ) {
    guard application.storeRevision != application.storeRevisionBefore else { return }
    let installed = installedStoreRevisions.snapshot()
    guard installed.store == application.storeRevisionBefore, installed.attributes == application.attributeRevision
    else { return }
    installedStoreRevisions.install(
      storeRevision: application.storeRevision,
      attributeRevision: application.attributeRevision
    )
  }

  /// `carried` split into the facts of `entityIDs` and the rest (#1319).
  private static func partition(
    _ carried: Set<InstantLiveTripleIdentity>,
    touching entityIDs: Set<String>
  ) -> (touched: Set<InstantLiveTripleIdentity>, untouched: Set<InstantLiveTripleIdentity>) {
    var touched: Set<InstantLiveTripleIdentity> = []
    var untouched: Set<InstantLiveTripleIdentity> = []
    for identity in carried {
      if entityIDs.contains(identity.entityID) { touched.insert(identity) } else { untouched.insert(identity) }
    }
    return (touched, untouched)
  }

  private func performPruneLiveQueryResults(
    policy: InstantLiveQueryResultPruningPolicy,
    now: InstantTimestamp,
    carriedReleasedIdentities: Set<InstantLiveTripleIdentity>,
    predecoded: [String: InstantUnloadedLiveQueryResultRead] = [:],
    phases: InstantPruneBatchPhases? = nil
  ) async throws -> InstantLiveQueryResultPruneBatchApplication {
    phases?.begin("active keys")
    // A registration loading its closed result back records itself with the live session only when it is done (#1131).
    let activeQueryKeys = await liveSession.activeQueryKeys().union(liveQueryRegistrations.keys)
    if let onActiveKeysCaptured =
      configuration.onLiveQueryResultPruneActiveKeysCapturedForTesting
    {
      await onActiveKeysCaptured(activeQueryKeys)
    }
    let application = try await pruneLiveQueryResultsBatch(
      policy: policy,
      now: now,
      preservingQueryKeys: activeQueryKeys,
      maximumRemovedTripleCount: configuration.liveQueryResultPruneBatchTripleCount,
      carriedReleasedIdentities: carriedReleasedIdentities,
      predecoded: predecoded,
      phases: phases
    )
    guard !application.result.removedQueryKeys.isEmpty || !application.result.unloadedQueryKeys.isEmpty else {
      return application
    }
    phases?.begin("unload")
    for key in Set(application.result.removedQueryKeys).union(application.result.unloadedQueryKeys) {
      await liveQueryResultState.unload(key: key)
    }
    InstantDiagnostics.shared.record(
      .debug,
      subsystem: "instant-swift-data-core",
      category: "query",
      event: "live-query-results.pruned",
      message: "Pruned unloaded persisted live query results and newly orphaned triples.",
      metadata: [
        "activeCount": String(activeQueryKeys.count),
        "remainingCount": String(application.result.remainingEntryCount),
        "remainingTripleCount": String(application.result.remainingTripleCount),
        "removedCount": String(application.result.removedQueryKeys.count),
        "unloadedCount": String(application.result.unloadedQueryKeys.count),
        "removedOrphanedTripleCount": String(
          application.result.removedOrphanedTripleCount
        ),
        "moreToRemove": String(application.hasMoreToRemove),
      ]
    )
    return application
  }

  /// One prune batch, in proportion to what it drops (#654). The caller holds the operation gate, or is bootstrapping.
  ///
  /// SQLite chooses the batch from the stored results' own rows and reads the facts those results hold; the hot store
  /// hands over its facts of only the entities they name; SQLite drops the results, and each entity no remaining result
  /// holds, in one transaction; the hot store retracts those entities' facts in place. A batch used to copy the hot
  /// store (`snapshot()`), build a dictionary of every fact to find the few it drops, diff the whole store into SQLite,
  /// and index the store again from the copy (`replaceSnapshot`): on build 118 an iPhone's prune held the operation
  /// gate 1,385 ms and 4,168 ms at about 40,000 facts, and the energy ledger named it the top cost.
  ///
  /// The decisions are the ones the whole-store prune made, from the same facts: ownership per released fact, and the
  /// whole-entity rule (#259) over every fact the hot store holds of each entity it might drop.
  private func pruneLiveQueryResultsBatch(
    policy: InstantLiveQueryResultPruningPolicy,
    now: InstantTimestamp,
    preservingQueryKeys: Set<String>,
    maximumRemovedTripleCount: Int?,
    carriedReleasedIdentities: Set<InstantLiveTripleIdentity>,
    predecoded: [String: InstantUnloadedLiveQueryResultRead] = [:],
    phases: InstantPruneBatchPhases? = nil
  ) async throws -> InstantLiveQueryResultPruneBatchApplication {
    var batch: InstantLiveQueryResultPruneBatch
    var staleAttempts = 0
    repeat {
      phases?.begin("choose")
      recordActorHop(.persistence)
      // #1319: the batch's own facts first; the carried ones join only where it releases another fact of their entity.
      batch = try await persistence.liveQueryResultPruneBatch(
        policy: policy,
        now: now,
        preservingQueryKeys: preservingQueryKeys,
        maximumRemovedTripleCount: maximumRemovedTripleCount,
        carriedReleasedIdentities: [],
        predecoded: predecoded
      )
      // #1500: a batch that only unloads closed results marks them where they are.
      guard !batch.removedQueryKeys.isEmpty || batch.unloadsResults else {
        return batch.applicationRemovingNothing
      }
      let (touched, untouched) = Self.partition(carriedReleasedIdentities, touching: batch.releasedEntityIDs)
      batch.releasedIdentities.formUnion(touched)
      phases?.begin("residency")
      recordActorHop(.store)
      let residency = await store.pruneResidency(of: batch.releasedIdentities)
      // #1133: from SQLite's delete to the store's retraction, the batch writes only these entities' facts, which no
      // open query holds. At bootstrap nothing holds the gate, so the marks change nothing.
      operationGate.markHolderWrites(batch.releasedEntityIDs)
      phases?.begin("apply")
      recordActorHop(.persistence)
      if var application = try await persistence.applyLiveQueryResultPruneBatch(
        batch,
        policy: policy,
        now: now,
        residency: residency
      ) {
        application.retainedReleasedIdentities.formUnion(untouched)
        if !application.removedFacts.isEmpty {
          phases?.begin("retract")
          recordActorHop(.store)
          await store.retractFactsReleasedByPrune(application.removedFacts)
          installedStoreRevisions.install(
            storeRevision: application.storeRevision,
            attributeRevision: application.attributeRevision
          )
        } else {
          installStoreRevisionOfAPruneThatRemovedOnlyDiskFacts(application)
        }
        if !application.unloadedEntityIDs.isEmpty {
          // #1500: the unloaded results' rows and facts stay on disk; memory releases, under this batch's gates, what no
          // loaded result owns, no write waits on and no observer shows, as the residency sweep does (#1145). What it
          // cannot release now stays the sweep's candidate.
          // #1129: a phase of its own: it reads the unloaded entities' ownership and outbox rows, then releases them.
          phases?.begin("release memory")
          recordActorHop(.persistence)
          if let decision = try await persistence.residencySweepDecision(for: application.unloadedEntityIDs) {
            var kept = decision.pending
            if !decision.releasable.isEmpty {
              recordActorHop(.store)
              kept.formUnion(await store.releaseEntitiesNoObserverShows(decision.releasable).shown)
            }
            residencySweep.keep(kept)
          } else {
            residencySweep.keep(application.unloadedEntityIDs)
          }
        }
        operationGate.markHolderWrites([])
        return application
      }
      operationGate.markHolderWrites([])
      // Something wrote SQLite between the batch's choice and its application, which the operation gate should rule
      // out: choose again, a few times, and otherwise leave the results for the next prune.
      staleAttempts += 1
    } while staleAttempts < 3
    InstantDiagnostics.shared.record(
      .notice,
      subsystem: "instant-swift-data-core",
      category: "query",
      event: "live-query-results.prune-batch-stale",
      message: "Left live query results for the next prune: the store changed under each batch chosen.",
      metadata: ["attempts": String(staleAttempts)]
    )
    return batch.applicationRemovingNothing
  }

  private func freshCachedQueryForClosedQuery(
    _ cachedQuery: InstantCachedQuery?,
    plan: InstantQueryPlan,
    state: InstantPersistenceState
  ) async -> InstantCachedQuery? {
    guard let cachedQuery else { return nil }
    guard cachedQuery.storeRevision != state.storeRevision
      || cachedQuery.attributeRevision != state.attributeRevision
    else { return cachedQuery }

    recordActorHop(.store)
    // `loadCompactStateSynchronizingStore` has already adopted the exact
    // persisted store revision. Re-materialize against that hot actor without
    // reconstructing or replacing its complete triple indexes again.
    let localEmission = await store.materializeEmission(plan)
    guard cachedQuery.emission.queryID == localEmission.queryID,
      cachedQuery.emission.values == localEmission.values,
      cachedQuery.emission.pageInfo == localEmission.pageInfo
    else {
      return nil
    }
    return cachedQuery
  }

  @concurrent
  public func cachedQuery(_ plan: InstantQueryPlan) async throws -> InstantCachedQuery? {
    recordActorHop(.persistence)
    return try await persistence.cachedQuery(cacheKey: plan.cacheKey)
  }

  @concurrent
  public func cachedQueries() async throws -> [InstantCachedQuery] {
    try await persistence.loadQueryCache()
  }

  @concurrent
  public func selectedAppID() async throws -> String? {
    try await persistence.loadMetadataValue(key: Self.selectedAppIDMetadataKey)
  }

  @concurrent
  public func saveSelectedAppID(_ appID: String) async throws -> String {
    let appID = appID.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !appID.isEmpty else {
      throw validationFailed(
        operation: "select app",
        message: "App id must not be empty.",
        recovery: "Pass an app id, or set INSTANT_APP_ID for a temporary override."
      )
    }

    await operationGate.enter()
    do {
      try await persistence.saveMetadataValue(
        appID,
        key: Self.selectedAppIDMetadataKey,
        updatedAt: configuration.now()
      )
      await operationGate.leave()
      return appID
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @concurrent
  public func syncState() async throws -> InstantSyncState {
    InstantSyncState(
      processedTransactionID: try await persistence.loadMetadataValue(
        key: processedTransactionIDMetadataKey
      )
    )
  }

  private func ensureLiveConnectionIfNeeded() async throws {
    guard configuration.liveTransport != nil else { return }
    guard configuration.autoConnectLiveTransport else { return }
    guard await !liveSession.isOpen else { return }
    // A scheduled reconnect owns the next connection (#296). Upstream `Reactor.js` reconnects only from
    // `_transportOnClose` through `_scheduleReconnect`; `_trySend` never starts a socket, and `_reconnectTimeoutMs`
    // resets only on init-ok. Build 72 cancelled the controller here and connected at once: every write reset the
    // backoff, and a socket death opened a second connection for the same failure.
    guard await !reconnectController.ownsNextConnection else { return }
    guard try await persistedConnectionState() != .closed else { return }
    _ = try await connectLiveSession(reportsFailure: true, onlyIfNeeded: true)
  }

  /// The claim a local write's save may make for it (#653): when the connection is open, the pump runs no pass, no
  /// server error pauses delivery or probes one write, and no explicit flush holds the lane, so the pump would claim and
  /// send the write at once. The save claims it only if nothing waits ahead of it either. The window goes out only on
  /// the session generation it was claimed for.
  private func claimAtSaveRequest() async -> InstantClaimAtSaveRequest? {
    guard configuration.liveTransport != nil, !mutationFlushGate.isHeldSnapshot else { return nil }
    recordActorHop(.deliveryPump)
    guard await mutationDeliveryPump.acceptsClaimsAtSave() else { return nil }
    let now = configuration.now()
    guard await mutationServerErrorBackoff.pauseDeadline(now: now.milliseconds) == nil,
      !(await mutationServerErrorBackoff.probesOneWrite)
    else { return nil }
    // The snapshot, not a hop onto the live session: this runs under the operation gate, and the session's actor may be
    // busy with a frame. A session that closes after this read fails the send, which releases the claim as a pass's
    // does; one replaced after it refuses the send (`InstantClaimedForEndedLiveSession`).
    guard let sessionGeneration = liveSession.openGenerationSnapshot else { return nil }
    return InstantClaimAtSaveRequest(
      claim: InstantAutomaticOutboxClaimRequest(
        claimantID: automaticDeliveryClaimantID,
        claimToken: UUID().uuidString.lowercased(),
        now: now
      ),
      sessionGeneration: sessionGeneration
    )
  }

  /// Starts the delivery pump. `pass` asks for a delivery pass; without it the pump only sends the windows writes' own
  /// saves claimed (#653).
  private func startLiveMutationDeliveryIfNeeded(pass: Bool = true) async {
    guard configuration.liveTransport != nil else { return }
    recordActorHop(.deliveryPump)
    await mutationDeliveryPump.request(
      priority: configuration.liveSyncTaskPriority,
      pass: pass,
      sleep: configuration.liveReconnectSleep
    ) { [weak self] work in
      guard let self else { return .finished }
      if case let .claimedAtSave(selection) = work {
        return await self.deliverClaimedAtSave(selection)
      }
      let liveSessionIsOpen = await self.liveSession.isOpen
      guard self.configuration.autoConnectLiveTransport || liveSessionIsOpen else {
        return .finished
      }
      do {
        try Task.checkCancellation()
        try await self.ensureLiveConnectionIfNeeded()
        guard await self.liveSession.isOpen else {
          // An explicit close wins over a queued or sleeping hydration retry.
          // Stop the pump instead of retaining the runtime and rereading a
          // durable outbox that the user has deliberately taken offline.
          return .finished
        }
        return await self.runAutomaticMutationPumpPass()
      } catch is CancellationError {
        return .finished
      } catch {
        await self.scheduleReconnect(
          after: error,
          event: "connection.optimistic-transaction-connect-failed",
          message: "Instant could not connect after an optimistic transaction and will retry."
        )
        return .finished
      }
    }
  }

  private func scheduleLiveMutationDeadlineWake(
    at deadlineMilliseconds: Int64?
  ) async {
    await mutationDeadlineWake.request(
      deadlineMilliseconds: deadlineMilliseconds,
      now: configuration.now,
      sleep: configuration.liveMutationDeadlineSleep
    ) { [weak self] in
      await self?.startLiveMutationDeliveryIfNeeded()
    }
  }

  /// Schedules one coalesced live outbox delivery pass without making the caller wait for
  /// SQLite hydration or WebSocket I/O. Public server-acceptance waiters poll durable state as
  /// their completion condition; they should not create an overlapping hydration pass on every
  /// poll tick.
  @concurrent
  package func requestLiveMutationDelivery() async {
    await startLiveMutationDeliveryIfNeeded()
  }

  @concurrent
  package func automaticMutationPumpIsIdleForTesting() async -> Bool {
    await mutationDeliveryPump.isIdleForTesting()
  }

  @concurrent
  package func automaticMutationPumpIsSuspendedForTesting() async -> Bool {
    await mutationDeliveryPump.isSuspendedForTesting()
  }

  /// Tasks the acknowledgement-deadline wake has started (#1142).
  @concurrent
  package func mutationDeadlineWakeTaskCountForTesting() async -> Int {
    await mutationDeadlineWake.startedTaskCountForTesting()
  }

  /// Exposes only the opaque claimant identity needed to exercise exact-token
  /// acknowledgement races without opening a WebSocket in persistence tests.
  package func automaticDeliveryClaimantIDForTesting() -> String {
    automaticDeliveryClaimantID
  }

  @concurrent
  package func liveReconnectControllerIsIdleForTesting() async -> Bool {
    await reconnectController.isIdleForTesting()
  }

  /// The scheduled reconnect waits for the transport's network path to come back (#669).
  @concurrent
  package func liveReconnectControllerIsWaitingForNetworkForTesting() async -> Bool {
    await reconnectController.isWaitingForNetwork
  }

  /// The live receiver has applied every frame it took from the socket and is waiting for the next one (#296).
  @concurrent
  package func liveReceiverIsWaitingForAFrameForTesting() async -> Bool {
    await liveSession.applierIsWaitingForAFrameForTesting()
  }

  /// The op of the server frame the live applier is applying, if any (#1796).
  @concurrent
  package func liveFrameBeingAppliedForTesting() async -> String? {
    await liveSession.frameBeingApplied()?.op
  }

  /// How far the open connection's receive side has come, nil while none is open (#1942).
  @concurrent
  func liveReceiveProgressForTesting() async -> InstantLiveReceiveProgress? {
    await liveSession.receiveProgress()
  }

  @concurrent
  package func exactCloseBackgroundTasksAreIdleForTesting() async -> Bool {
    await exactCloseBackgroundTaskIdleState().allIdle
  }

  /// The background owners that are not idle, by name; empty when all are idle.
  @concurrent
  package func exactCloseBackgroundTaskNonIdleOwnersForTesting() async -> [String] {
    await exactCloseBackgroundTaskIdleState().nonIdleOwnerNames
  }

  private func exactCloseBackgroundTaskIdleState() async
    -> InstantRuntimeExactCloseIdleState
  {
    let reconnectIsIdle = await reconnectController.isIdleForTesting()
    let receiverIsIdle = await liveSession.receiverTaskIsIdleForTesting()
    let mutationDeliveryIsIdle = await mutationDeliveryPump.isIdleForTesting()
    return InstantRuntimeExactCloseIdleState(
      automaticLiveConnection: automaticLiveConnectionTaskOwner.isIdle,
      startupCookieSync: startupCookieSyncTaskOwner.isIdle,
      cadencePrune: cadencePruneOwner.isIdle,
      reconnect: reconnectIsIdle,
      receiver: receiverIsIdle,
      mutationDeliveryPump: mutationDeliveryIsIdle,
      explicitMutationFlush: explicitMutationFlushOwner.isIdle,
      streamWriterCatchUp: streamWriterCatchUpOwner.isIdle
    )
  }

  @concurrent
  package func operationGateWaiterCountForTesting() async -> Int {
    await operationGate.waiterCount
  }

  /// The connection status read under the operation gate (tests only), as `connectionStatus()` read it before #1132,
  /// for a test to compare with what `connectionStatus()` answers now.
  @concurrent
  package func connectionStatusUnderTheGateForTesting() async throws -> InstantConnectionStatus {
    await enterOperationGate(operation: "test status read")
    do {
      let status = try await connectionStatusWithGateHeld()
      await leaveOperationGate()
      return status
    } catch {
      await leaveOperationGate()
      throw error
    }
  }

  /// Holds the operation gate while `body` runs (tests only), as any holder does: a test pauses inside `body` to show
  /// what waits for the gate and what does not (#1132).
  @concurrent
  package func holdingOperationGateForTesting(_ body: @Sendable () async -> Void) async {
    await enterOperationGate(operation: "test holder")
    await body()
    await leaveOperationGate()
  }

  @concurrent
  package func serverApplyGateWaiterCountForTesting() async -> Int {
    await serverApplyGate.waiterCount
  }

  /// How many live-query results the persistence saved, and the writes and bytes of result JSON it made (#566).
  package func liveQueryResultJSONWriteStatsForTesting() async -> (saves: Int, writes: Int, bytes: Int) {
    await persistence.liveQueryResultJSONWriteStatsForTesting()
  }

  /// How many SQLite pages the persistence's connection has written, and the page size (#566).
  package func sqlitePagesWrittenForTesting() async -> (pages: Int, pageSize: Int) {
    (try? await persistence.sqlitePagesWrittenForTesting()) ?? (0, 0)
  }

  /// How many presence and broadcast writes wait for `room`'s lane in the live session (#461).
  package func roomPresenceLaneWaiterCountForTesting(_ room: InstantRoomHandle) async -> Int {
    await liveSession.roomLaneWaiterCount(room)
  }

  /// Whether `queryOnce(plan)` answers from the device: the server answered this exact query on the open socket.
  ///
  /// Observers see the server's rows a moment before the answer is recorded, so a test that reacts to the rows waits
  /// for this before it expects a local answer.
  @concurrent
  /// How many live-query keys the acknowledgement state remembers (#541).
  package func liveQueryAcknowledgementKeyCountForTesting() async -> Int {
    await liveQueryAcknowledgements.keyCount
  }

  package func isAnsweredOnCurrentSocketForTesting(_ plan: InstantQueryPlan) async throws -> Bool {
    let registrationKey = try InstantLiveQueryEncoder.registrationKey(for: InstantLiveQueryEncoder.encode(plan))
    return await liveSession.isAnsweredOnCurrentSocket(key: registrationKey)
  }

  package func installedStoreRevisionsForTesting() -> (store: Int64, attributes: Int64) {
    installedStoreRevisions.snapshot()
  }

  @concurrent
  package func liveActiveQueryKeysForTesting() async -> Set<String> {
    await liveSession.activeQueryKeys()
  }

  @concurrent
  package func liveQueryResultActiveKeysForTesting() async -> Set<String> {
    await liveQueryResultState.activeKeysForTesting()
  }

  /// Marks `keys` as queries whose registration is under way, so the prune keeps their stored results as it keeps a
  /// registering query's (#1131). A measurement on a copy of a device's store has no socket to open its queries with
  /// (#1319); give each lease back with ``endLiveQueryRegistrationForTesting(_:)``.
  func beginLiveQueryRegistrationsForTesting(_ keys: Set<String>) async -> [InstantLiveQueryRegistrations.Lease] {
    var leases: [InstantLiveQueryRegistrations.Lease] = []
    for key in keys.sorted() { leases.append(await liveQueryRegistrations.begin(key)) }
    return leases
  }

  func endLiveQueryRegistrationForTesting(_ lease: InstantLiveQueryRegistrations.Lease) {
    liveQueryRegistrations.end(lease)
  }

  /// What holds the server-apply gate now, with no hop onto it (#1319).
  package func serverApplyGateHolderForTesting() -> String? {
    serverApplyGate.snapshot.holder
  }

  private func startAutomaticLiveConnectionIfNeeded() {
    guard configuration.liveTransport != nil else { return }
    guard configuration.autoConnectLiveTransport else { return }
    recordActorHop(.task)
    _ = automaticLiveConnectionTaskOwner.start(priority: configuration.liveSyncTaskPriority) { [weak self] in
      guard let self else { return }
      await self.configuration.onAutomaticLiveConnectionTaskStartedForTesting?()
      do {
        try Task.checkCancellation()
        try await self.ensureLiveConnectionIfNeeded()
      } catch is CancellationError {
        return
      } catch {
        // A close request can arrive while a cancellation-insensitive
        // connector unwinds with its own error. Cancellation still owns that
        // terminal transition and must not create a reconnect task.
        guard !Task.isCancelled else { return }
        await self.scheduleReconnect(
          after: error,
          event: "connection.auto-connect-failed",
          message: "Automatic Instant connection failed and will retry."
        )
      }
    }
  }

  private func startUserCookieSyncOnStartup() {
    // Without a first-party URL `syncUserCookieOnStartup` returns at once, so a task would only be a job for the
    // cooperative pool to schedule at every launch (#403). Close and the idle checks treat an owner that never started
    // a task as idle.
    guard configuration.firstPartyURL != nil else { return }
    recordActorHop(.task)
    _ = startupCookieSyncTaskOwner.start(priority: .utility) { [weak self] in
      guard let self else { return }
      await self.configuration.onStartupCookieSyncTaskStartedForTesting?()
      do {
        try Task.checkCancellation()
        try await self.syncUserCookieOnStartup()
      } catch is CancellationError {
        return
      } catch {
        // Startup cookie sync is deliberately non-fatal. The throwing helper
        // preserves cancellation so exact close can still own its full tail.
      }
    }
  }

  private func reconnectAfterAuthChangeIfNeeded() async {
    guard configuration.liveTransport != nil else { return }
    guard configuration.autoConnectLiveTransport else { return }
    guard (try? await persistedConnectionState()) != .closed else { return }
    // Upstream `updateUser`, run by `changeCurrentUser`, resets `_reconnectTimeoutMs` before it closes the socket (#669).
    recordActorHop(.reconnectController)
    await reconnectController.resetBackoff()
    do {
      _ = try await connectLiveSession(reportsFailure: false)
    } catch {
      await scheduleReconnect(
        after: error,
        event: "connection.auth-reconnect-failed",
        message: "Instant could not reconnect after authentication changed and will retry."
      )
    }
  }

  @concurrent
  public func markProcessedTransaction(id transactionID: String) async throws -> InstantSyncState {
    let transactionID = transactionID.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !transactionID.isEmpty else {
      throw validationFailed(
        operation: "mark processed transaction",
        message: "Transaction id must not be empty.",
        recovery: "Pass the Instant transaction id that has been fully processed."
      )
    }

    await operationGate.enter()
    do {
      try await persistence.saveMetadataValue(
        transactionID,
        key: processedTransactionIDMetadataKey,
        updatedAt: configuration.now()
      )
      _ = try? await publishConnectionStatusWithGateHeld()
      await operationGate.leave()
      return InstantSyncState(processedTransactionID: transactionID)
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  /// How the connection is doing, from counters kept in memory: no operation gate, no SQLite, no actor hop (#482).
  ///
  /// ``connectionStatus()`` waits for the operation gate and reads SQLite; a save lane deciding whether a failing
  /// write may be set aside needs only whether the socket is open and whether writes and results get through. Each
  /// date is from the configured clock (`InstantRuntimeConfiguration.now`) and is nil until its event first happens in
  /// this process.
  public func connectionHealth() -> InstantConnectionHealth {
    connectionHealthRecorder.health(
      isOpen: configuration.liveTransport != nil && liveSession.isOpenSnapshot
    )
  }

  /// Writes nothing: no live query's stored result waits to be written.
  ///
  /// Every refresh stores its result before it is applied, as its ownership rows and a header (#1426), so the next
  /// launch, after a background, a termination or a kill, starts from the newest results. Until #1426 a refreshed
  /// result's whole JSON waited in memory for this call, an unsubscribe or the close; an app that calls it on background
  /// and termination needs no change.
  public func flushPendingLiveQueryResults() async throws {}

  /// What holds the operation gate now, with no hop onto the gate (freeze-185 item 7): the holder, the phase it named
  /// last, since when, and the queue behind it. Like any snapshot, it can change right after it is read.
  public func operationGateSnapshot() -> InstantOperationGateSnapshot {
    let snapshot = operationGate.snapshot
    return InstantOperationGateSnapshot(
      holder: snapshot.holder,
      holderPhase: snapshot.holderPhase,
      heldSince: snapshot.heldSince,
      waiterCount: snapshot.waiterCount,
      longestWaitingSince: snapshot.longestWaitingSince
    )
  }

  @concurrent
  public func connectionStatus() async throws -> InstantConnectionStatus {
    if let inputs = latestConnectionStatusInputs.withLock({ $0 }) {
      return await connectionStatus(from: inputs)
    }
    // Before the first status, or after one that could not be read: read it under the gate, as before (#1132).
    await operationGate.enter(writes: [])
    do {
      let status = try await connectionStatusWithGateHeld()
      await operationGate.leave()
      return status
    } catch {
      await operationGate.leave()
      if configuration.liveTransport != nil {
        await liveSession.close()
      }
      throw error
    }
  }

  @concurrent
  public func observeConnectionStatus() async throws -> AsyncStream<InstantConnectionStatus> {
    // #1132: the registry's latest published status, in the same turn as any publish, so the observer can neither miss
    // one nor start from a stale read; the gate held for this read guarded exactly that.
    if let stream = await connectionStatusObservers.observeLatest(key: configuration.appID) {
      return stream
    }
    await operationGate.enter(writes: [])
    do {
      let status = try await connectionStatusWithGateHeld()
      await connectionStatusObservers.seedLatest(status, for: configuration.appID)
      let stream = await connectionStatusObservers.observe(
        key: configuration.appID,
        current: status
      )
      await operationGate.leave()
      return stream
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @discardableResult
  @concurrent
  public func connect() async throws -> InstantConnectionStatus {
    recordActorHop(.reconnectController)
    await reconnectController.cancelAndWait()
    return try await connectLiveSession(reportsFailure: true)
  }

  private func connectLiveSession(
    reportsFailure: Bool,
    onlyIfNeeded: Bool = false
  ) async throws -> InstantConnectionStatus {
    let startedAt = Date()
    var enteredConnectionGate = false
    var enteredOperationGate = false
    do {
      recordActorHop(.connectionGate)
      try await connectionGate.enterUnlessCancelled(operation: "connect live session")
      enteredConnectionGate = true
      recordActorHop(.operationGate)
      try await operationGate.enterUnlessCancelled(operation: "connect live session")
      enteredOperationGate = true
      if onlyIfNeeded || !reportsFailure {
        let persistedState = try await persistedConnectionState()
        let liveSessionIsOpen = await liveSession.isOpen
        if persistedState == .closed || (onlyIfNeeded && liveSessionIsOpen) {
          let status = try await connectionStatusWithGateHeld()
          recordActorHop(.operationGate)
          await operationGate.leave()
          enteredOperationGate = false
          recordActorHop(.connectionGate)
          await connectionGate.leave()
          enteredConnectionGate = false
          InstantDiagnostics.shared.record(
            .debug,
            subsystem: "instant-swift-data-core",
            category: "connection",
            event: "connection.open-reused",
            message: liveSessionIsOpen
              ? "Reused the existing Instant connection."
              : "Preserved the explicitly closed Instant connection.",
            metadata: [
              "appID": configuration.appID,
              "state": status.state.rawValue,
            ]
          )
          return status
        }
      }
      // Logged once the call has decided to open, so `open-started` counts connections, not reused ones (#296).
      InstantDiagnostics.shared.record(
        .info,
        subsystem: "instant-swift-data-core",
        category: "connection",
        event: "connection.open-started",
        message: "Opening the Instant connection.",
        metadata: [
          "appID": configuration.appID,
          "transport": configuration.liveTransport == nil ? "local-cache" : "websocket",
          "isReconnect": String(!reportsFailure),
          "websocketHost": configuration.websocketURI.host ?? "unknown",
        ]
      )
      // One attempt to open a session, from here to the end of this block (#669).
      let connectAttempt = InstantEnergyMeter.beginSpan(.connectAttempt)
      defer { connectAttempt.end() }
      /// How this attempt's socket was asked to reach the network, for its route watcher (#1237).
      var liveRoute: InstantLiveRouteOpening?
      if let liveTransport = configuration.liveTransport {
        recordActorHop(.persistence)
        if let blocker = try await persistence.synchronizationBlocker() {
          await mutationDeliveryPump.suspend()
          let error = blocker.error(operation: "open Instant live connection")
          try await saveErroredConnectionMetadataWithGateHeld(error: error)
          if reportsFailure {
            _ = try? await publishConnectionStatusWithGateHeld()
          }
          throw error
        }
        recordActorHop(.persistence)
        let session = try await persistence.loadAuthSession(key: authSessionKey)
        let cachedServerAttributes = await loadCachedServerAttributes()
        recordActorHop(.operationGate)
        await operationGate.leave()
        enteredOperationGate = false
        // #1237: the attempt asks the system for a route that is not expensive whenever the path has one, so Wi-Fi
        // Assist cannot open it over cellular while Wi-Fi is the path; one that fails is followed by one on any network.
        let routeMonitor = liveTransport.networkPath.monitor
        let routeAtOpen = routeMonitor?.routeMark
        let asksForNonexpensiveRoute = routeMonitor?.asksForNonexpensiveRoute(now: configuration.liveRouteNow()) ?? false
        do {
          recordActorHop(.liveSession)
          do {
            try await liveSession.open(
              request: InstantLiveSessionRequest(
                appID: configuration.appID,
                websocketURI: configuration.websocketURI,
                refreshToken: session?.refreshToken,
                allowsExpensiveNetworkAccess: !asksForNonexpensiveRoute
              ),
              transport: liveTransport,
              makeID: configuration.makeID,
              cachedServerAttributes: cachedServerAttributes
            )
          } catch {
            if asksForNonexpensiveRoute, !(error is CancellationError), let routeMonitor {
              recordNonexpensiveSocketRouteFailed(error, monitor: routeMonitor)
            }
            throw error
          }
          if let routeMonitor, let routeAtOpen {
            if asksForNonexpensiveRoute { routeMonitor.recordNonexpensiveRouteSucceeded() }
            liveRoute = InstantLiveRouteOpening(
              asksForNonexpensiveRoute: asksForNonexpensiveRoute,
              mark: routeAtOpen,
              monitor: routeMonitor,
              networkPath: liveTransport.networkPath,
              websocketURI: configuration.websocketURI
            )
          }
          // The server answered `init-ok`, where upstream resets `_reconnectTimeoutMs` (#669).
          recordActorHop(.reconnectController)
          await reconnectController.recordSessionOpened()
          recordActorHop(.liveSession)
          let openedServerAttributesSnapshot = await liveSession.currentServerAttributesSnapshot()
          recordActorHop(.operationGate)
          try await operationGate.enterUnlessCancelled(operation: "install opened live session")
          enteredOperationGate = true
          // Store the server's attribute set before anything reads the cache. Namespaces added
          // to the schema after this device's last sync are unknown to it until this runs, and
          // an unknown namespace cannot even be subscribed to, so nothing else would ever
          // deliver them. When the server confirmed our cached `attrs-hash` matched (#1805),
          // those exact attributes are already persisted in SQLite.
          if !openedServerAttributesSnapshot.unchangedOnInit {
            try await applyServerAttributesWithGateHeld(openedServerAttributesSnapshot.attrs)
            if let hash = openedServerAttributesSnapshot.hash, !hash.isEmpty,
              !openedServerAttributesSnapshot.attrs.isEmpty
            {
              await saveCachedServerAttributes(
                InstantRuntimeLiveSession.CachedServerAttributes(
                  hash: hash,
                  attrs: openedServerAttributesSnapshot.attrs
                )
              )
            }
          }
          let reservedMutationIDs = await automaticMutationRetryReservations.snapshot()
          recordActorHop(.persistence)
          let hasPersistedTransientFailure =
            try await persistence.hasAutomaticFailedMutationRetryCandidate(
              excludingMutationIDs: reservedMutationIDs
            )
          if hasPersistedTransientFailure {
            InstantDiagnostics.shared.record(
              .debug,
              subsystem: "instant-swift-data-core",
              category: "outbox",
              event: "outbox.failed-mutation-retry.scheduled",
              message:
                "Scheduled indexed failed-mutation retry after the live session opened.",
              metadata: ["appID": configuration.appID]
            )
          }
          // Upstream installs WebSocket handlers before opening. Swift persists
          // the server attribute bootstrap first, so atomically consume any
          // failure captured in that receiver-free interval before `.opened`.
          await configuration.onLiveSessionOpenedBeforeReceiverStartForTesting?()
          recordActorHop(.liveSession)
          try await liveSession.startReceiving(
            onEvent: { [weak self] event, attributes, mutationClaimToken in
              guard let self else { return }
              try await self.handleLiveServerEvent(
                event,
                serverAttributes: attributes,
                mutationClaimToken: mutationClaimToken
              )
            },
            onEventAcquired: configuration.onLiveReceiverEventAcquiredForTesting,
            priority: configuration.liveSyncTaskPriority,
            onRoomEvent: { [weak self] event, room, sessionID in
              guard let self else { return }
              await self.handleLiveRoomEvent(event, room: room, sessionID: sessionID)
            },
            onFailure: { [weak self] error in
              guard let self else { return }
              await self.handleLiveSessionFailure(error)
            }
          )
          recordActorHop(.operationGate)
          await operationGate.leave()
          enteredOperationGate = false
        } catch is CancellationError {
          if enteredOperationGate {
            recordActorHop(.operationGate)
            await operationGate.leave()
            enteredOperationGate = false
          }
          recordActorHop(.liveSession)
          await liveSession.close()
          throw CancellationError()
        } catch {
          if enteredOperationGate {
            recordActorHop(.operationGate)
            await operationGate.leave()
            enteredOperationGate = false
          }
          recordActorHop(.liveSession)
          await liveSession.close()
          recordActorHop(.operationGate)
          try await operationGate.enterUnlessCancelled(
            operation: "record failed live session open"
          )
          enteredOperationGate = true
          try await saveErroredConnectionMetadataWithGateHeld(error: error)
          // #2037: a reconnect's failed attempt is published too, so the status follows a cause that changes.
          _ = try? await publishConnectionStatusWithGateHeld()
          throw error
        }
      }
      if !enteredOperationGate {
        recordActorHop(.operationGate)
        try await operationGate.enterUnlessCancelled(operation: "finish live session open")
        enteredOperationGate = true
      }
      let status = try await saveOpenedConnectionMetadataPublishingStatusWithGateHeld()
      explicitMutationFlushOwner.resume()
      recordActorHop(.operationGate)
      await operationGate.leave()
      enteredOperationGate = false
      if configuration.liveTransport != nil {
        await mutationDeliveryPump.resume()
        await startLiveMutationDeliveryIfNeeded()
        // The streams this device writes catch up beside the outbox rather than ahead of it, and one stream the
        // server refuses or leaves unanswered does not end the connection (#329).
        startStreamWriterCatchUp()
      }
      recordActorHop(.connectionGate)
      await connectionGate.leave()
      enteredConnectionGate = false
      InstantDiagnostics.shared.record(
        .notice,
        subsystem: "instant-swift-data-core",
        category: "connection",
        event: "connection.open-completed",
        message: "Instant connection opened.",
        metadata: [
          "appID": configuration.appID,
          "state": status.state.rawValue,
          "authenticated": String(status.isAuthenticated),
          "pendingMutationCount": String(status.pendingMutationCount),
          "durationMilliseconds": String(
            Int64((Date().timeIntervalSince(startedAt) * 1_000).rounded())
          ),
          "route": liveRoute.map { $0.asksForNonexpensiveRoute ? "not-expensive" : "any-network" } ?? "unwatched",
          "path": liveRoute?.mark.path.logDescription ?? "",
        ]
      )
      if configuration.liveTransport != nil {
        InstantNetworkRouteMeter.shared.socketOpened(
          liveRoute?.asksForNonexpensiveRoute == true ? .nonexpensiveRoute : .anyNetwork
        )
      }
      if let liveRoute {
        await watchLiveRouteIfNeeded(liveRoute)
      }
      return status
    } catch is CancellationError {
      if enteredOperationGate {
        recordActorHop(.operationGate)
        await operationGate.leave()
      }
      if enteredConnectionGate {
        await connectionGate.leave()
      }
      throw CancellationError()
    } catch {
      if enteredOperationGate {
        recordActorHop(.operationGate)
        await operationGate.leave()
      }
      if enteredConnectionGate {
        await connectionGate.leave()
      }
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "connection",
        event: "connection.open-failed",
        message: "Instant connection failed to open.",
        metadata: connectionFailureMetadata(error).merging([
          "isReconnect": String(!reportsFailure),
          "durationMilliseconds": String(
            Int64((Date().timeIntervalSince(startedAt) * 1_000).rounded())
          ),
        ]) { _, new in new }
      )
      throw error
    }
  }

  @discardableResult
  @concurrent
  public func closeConnection() async throws -> InstantConnectionStatus {
    // Latch every background producer before waiting on connection work. A
    // task that already owns the connection gate sees cancellation and leaves;
    // no new automatic task can enter behind this close.
    let automaticLiveConnectionTask = automaticLiveConnectionTaskOwner.requestStop()
    let startupCookieSyncTask = startupCookieSyncTaskOwner.requestStop()
    let cadencePruneTask = cadencePruneOwner.requestStop()
    let residencySweepTask = residencySweepOwner.requestStop()
    let reconnectTask = await reconnectController.requestStop()
    let liveRouteWatcherTask = liveRouteWatcherOwner.requestStop()
    await mutationDeliveryPump.suspend()
    let explicitMutationFlushTask = explicitMutationFlushOwner.requestStop()
    let streamWriterCatchUpTask = streamWriterCatchUpOwner.requestStop()
    await connectionGate.enter()
    // Explicit response disposition uses the operation gate. Keep it free
    // while synchronously aborted transport work, renewal, and exact-token
    // disposition finish; only then may durable `.closed` become visible.
    await explicitMutationFlushTask.wait()
    // Lock order is server apply, then operation. A refresh that was already in
    // progress must either commit or fail before `.closed` becomes durable, and
    // no later refresh may cross that explicit-close boundary.
    await serverApplyGate.enter(operation: "close connection")
    var enteredServerApplyGate = true
    recordActorHop(.operationGate)
    await operationGate.enter()
    var enteredOperationGate = true
    // Invalidate the receiver generation and close its wire now, but retain
    // the exact task handle. Receiver event/failure callbacks can be waiting on
    // the operation gate, so their join belongs strictly after this gate.
    recordActorHop(.liveSession)
    let receiverTask = await liveSession.beginClose()
    do {
      _ = try await releaseAutomaticOutboxClaimsWithGateHeld()
      try await saveClosedConnectionMetadataWithGateHeld()
      let status = try await publishConnectionStatusWithGateHeld()
      recordActorHop(.operationGate)
      await operationGate.leave()
      enteredOperationGate = false
      await serverApplyGate.leave()
      enteredServerApplyGate = false
      await waitForExactCloseBackgroundTasks(
        automaticLiveConnectionTask: automaticLiveConnectionTask,
        startupCookieSyncTask: startupCookieSyncTask,
        reconnectTask: reconnectTask,
        receiverTask: receiverTask,
        streamWriterCatchUpTask: streamWriterCatchUpTask
      )
      // The cadence prune stops between batches once cancelled (#1129); a later refresh starts it again.
      await cadencePruneTask.wait()
      cadencePruneOwner.resume()
      // So does the residency sweep (#1145); a later write starts it again.
      await residencySweepTask.wait()
      residencySweepOwner.resume()
      // The route watcher only waits for the path; a later open starts another (#1237).
      await liveRouteWatcherTask.wait()
      liveRouteWatcherOwner.resume()
      InstantNetworkRouteMeter.shared.socketClosed()
      explicitMutationFlushOwner.resume()
      streamWriterCatchUpOwner.resume()
      await connectionGate.leave()
      return status
    } catch {
      if enteredOperationGate {
        recordActorHop(.operationGate)
        await operationGate.leave()
      }
      if enteredServerApplyGate {
        await serverApplyGate.leave()
      }
      await waitForExactCloseBackgroundTasks(
        automaticLiveConnectionTask: automaticLiveConnectionTask,
        startupCookieSyncTask: startupCookieSyncTask,
        reconnectTask: reconnectTask,
        receiverTask: receiverTask,
        streamWriterCatchUpTask: streamWriterCatchUpTask
      )
      // The cadence prune stops between batches once cancelled (#1129); a later refresh starts it again.
      await cadencePruneTask.wait()
      cadencePruneOwner.resume()
      // So does the residency sweep (#1145); a later write starts it again.
      await residencySweepTask.wait()
      residencySweepOwner.resume()
      await liveRouteWatcherTask.wait()
      liveRouteWatcherOwner.resume()
      explicitMutationFlushOwner.resume()
      streamWriterCatchUpOwner.resume()
      await connectionGate.leave()
      throw error
    }
  }

  private func waitForExactCloseBackgroundTasks(
    automaticLiveConnectionTask: InstantRuntimeExactTaskOwner.Handle,
    startupCookieSyncTask: InstantRuntimeExactTaskOwner.Handle,
    reconnectTask: InstantRuntimeExactTaskOwner.Handle,
    receiverTask: InstantRuntimeExactTaskOwner.Handle,
    streamWriterCatchUpTask: InstantRuntimeExactTaskOwner.Handle
  ) async {
    let watchdogSleep = configuration.exactCloseWatchdogSleep
    let watchdog = Task { [weak self] in
      do {
        try await watchdogSleep(5_000)
        try Task.checkCancellation()
      } catch {
        return
      }
      guard let self else { return }
      let state = await self.exactCloseBackgroundTaskIdleState()
      guard !state.allIdle else { return }
      InstantDiagnostics.shared.record(
        .warning,
        subsystem: "instant-swift-data-core",
        category: "connection",
        event: "connection.close-cleanup-stalled",
        message:
          "Instant close has waited 5 seconds for exact background cleanup and will continue waiting.",
        metadata: [
          "appID": self.configuration.appID,
          "nonIdleOwners": state.nonIdleOwnerNames.joined(separator: ", "),
          "automaticLiveConnectionIdle": String(state.automaticLiveConnection),
          "startupCookieSyncIdle": String(state.startupCookieSync),
          "reconnectIdle": String(state.reconnect),
          "receiverIdle": String(state.receiver),
          "mutationDeliveryPumpIdle": String(state.mutationDeliveryPump),
          "explicitMutationFlushIdle": String(state.explicitMutationFlush),
          "streamWriterCatchUpIdle": String(state.streamWriterCatchUp),
        ]
      )
    }
    async let automaticLiveConnection: Void = automaticLiveConnectionTask.wait()
    async let startupCookieSync: Void = startupCookieSyncTask.wait()
    async let reconnect: Void = reconnectTask.wait()
    async let receiver: Void = receiverTask.wait()
    async let mutationDelivery: Void = mutationDeliveryPump.waitUntilStopped()
    async let streamWriterCatchUp: Void = streamWriterCatchUpTask.wait()
    _ = await (
      automaticLiveConnection,
      startupCookieSync,
      reconnect,
      receiver,
      mutationDelivery,
      streamWriterCatchUp
    )
    watchdog.cancel()
    await watchdog.value
  }

  private func connectionStatusWithGateHeld(
    pendingMutationCount knownPendingMutationCount: Int? = nil
  ) async throws -> InstantConnectionStatus {
    let keys = connectionStatusKeys
    let inputs: InstantConnectionStatusInputs
    do {
      inputs = try await withPersistence { persistence in
        try Self.connectionStatusInputs(
          in: persistence,
          keys: keys,
          knownPendingMutationCount: knownPendingMutationCount
        )
      }
    } catch {
      latestConnectionStatusInputs.withLock { $0 = nil }
      throw error
    }
    latestConnectionStatusInputs.withLock { $0 = inputs }
    return await connectionStatus(from: inputs)
  }

  /// Forgets the remembered status inputs before a write of what they read that publishes no status (#1132): the
  /// connection's lifecycle (opened, closed, errored) and a write's failure. The next status read reads under the gate.
  private func forgetConnectionStatusInputs() {
    latestConnectionStatusInputs.withLock { $0 = nil }
  }

  /// Reads the first connection status and auth session for the reads and observations that answer without the
  /// operation gate (#1132); one that cannot be read leaves its read to the gate, as before.
  private func seedStatusAndSessionReads() async {
    await enterOperationGate(operation: "seed status and session reads", writes: [])
    if let status = try? await connectionStatusWithGateHeld() {
      await connectionStatusObservers.seedLatest(status, for: configuration.appID)
    }
    do {
      let session = try await persistence.loadAuthSession(key: authSessionKey)
      await authSessionObservers.seedLatest(session)
    } catch {}
    await leaveOperationGate()
  }

  /// The SQLite half of a connection status, read inside one persistence turn (#403). These six reads were six
  /// awaits before; they run in the same order: the pending count, the session, the processed transaction, the
  /// stored state, the last error, and the synchronization blocker.
  private static func connectionStatusInputs(
    in persistence: isolated SQLitePersistenceStore,
    keys: InstantConnectionStatusKeys,
    knownPendingMutationCount: Int?
  ) throws -> InstantConnectionStatusInputs {
    let pendingMutationCount: Int
    if let knownPendingMutationCount {
      pendingMutationCount = knownPendingMutationCount
    } else {
      pendingMutationCount = try persistence.countOutboxMutations(status: .pending)
    }
    let session = try persistence.loadAuthSession(key: keys.authSession)
    let processedTransactionID = try persistence.loadMetadataValue(
      key: keys.processedTransactionID
    )
    let storedState = try persistence.loadMetadataValue(key: keys.connectionState)
      .flatMap(InstantConnectionState.init(rawValue:))
      ?? .opened
    let lastErrorMessage = try persistence.loadMetadataValue(key: keys.connectionLastError)
    let synchronizationBlocker = try persistence.synchronizationBlocker()
    let connectionFailure = try persistence.loadMetadataValue(key: keys.connectionFailure)
      .flatMap(InstantConnectionFailure.init(storedJSON:))
    return InstantConnectionStatusInputs(
      pendingMutationCount: pendingMutationCount,
      session: session,
      processedTransactionID: processedTransactionID,
      storedState: storedState,
      lastErrorMessage: lastErrorMessage,
      synchronizationBlocker: synchronizationBlocker,
      connectionFailure: connectionFailure
    )
  }

  private var connectionStatusKeys: InstantConnectionStatusKeys {
    InstantConnectionStatusKeys(
      authSession: authSessionKey,
      processedTransactionID: processedTransactionIDMetadataKey,
      connectionState: connectionStateMetadataKey,
      connectionLastError: connectionLastErrorMetadataKey,
      connectionFailure: connectionFailureMetadataKey
    )
  }

  /// Completes a connection status from its SQLite half; the live session's open flag is the only other input.
  private func connectionStatus(
    from inputs: InstantConnectionStatusInputs
  ) async -> InstantConnectionStatus {
    let liveSessionIsOpen: Bool
    if configuration.liveTransport != nil {
      recordActorHop(.liveSession)
      liveSessionIsOpen = await liveSession.isOpen
    } else {
      // `connectionState(_:isAuthenticated:liveSessionIsOpen:)` reads the flag only when a live transport is
      // configured, so without one the hop would buy nothing.
      liveSessionIsOpen = false
    }
    let state = connectionState(
      inputs.storedState,
      isAuthenticated: inputs.session != nil,
      liveSessionIsOpen: liveSessionIsOpen
    )
    return InstantConnectionStatus(
      appID: configuration.appID,
      apiURI: configuration.apiURI,
      websocketURI: configuration.websocketURI,
      transport: configuration.liveTransport == nil ? .localCacheOnly : .webSocket,
      state: state,
      isAuthenticated: inputs.session != nil,
      userID: inputs.session?.userID,
      pendingMutationCount: inputs.pendingMutationCount,
      processedTransactionID: inputs.processedTransactionID,
      lastErrorMessage: inputs.lastErrorMessage,
      synchronizationBlocker: inputs.synchronizationBlocker,
      interruption: connectionInterruption(state: state, inputs: inputs)
    )
  }

  /// Why changes are not reaching Instant now (#2037): the stored failure while the connection is `.errored`, a rate
  /// limit the server answered on the open socket, each read on the network path as it is now, so a path that went away
  /// after the failure reads as no network. A lock read of the path's newest answer, with no hop.
  private func connectionInterruption(
    state: InstantConnectionState,
    inputs: InstantConnectionStatusInputs
  ) -> InstantSyncInterruption? {
    let path = configuration.liveTransport?.networkPath.monitor?.routeMark.path
    switch state {
    case .errored:
      let failure =
        inputs.connectionFailure
        ?? InstantConnectionFailure(
          kind: .other,
          sinceMilliseconds: configuration.now().milliseconds,
          detail: inputs.lastErrorMessage ?? "The Instant connection failed."
        )
      return InstantSyncInterruption(failure: failure, path: path)
    case .opened, .authenticated:
      return rateLimit.withLock { $0 }.map { InstantSyncInterruption(failure: $0, path: path) }
    case .connecting, .closed:
      return nil
    }
  }

  @discardableResult
  private func publishConnectionStatusWithGateHeld(
    pendingMutationCount: Int? = nil
  ) async throws -> InstantConnectionStatus {
    let status = try await connectionStatusWithGateHeld(
      pendingMutationCount: pendingMutationCount
    )
    await publishConnectionStatus(status)
    return status
  }

  /// Publishes a status whose SQLite half was read in the same persistence turn as the write that changed it (#403).
  @discardableResult
  private func publishConnectionStatus(
    from inputs: InstantConnectionStatusInputs
  ) async -> InstantConnectionStatus {
    latestConnectionStatusInputs.withLock { $0 = inputs }
    let status = await connectionStatus(from: inputs)
    await publishConnectionStatus(status)
    return status
  }

  private func publishConnectionStatus(_ status: InstantConnectionStatus) async {
    connectionHealthRecorder.recordPendingCount(status.pendingMutationCount)
    recordActorHop(.observers)
    await connectionStatusObservers.publish(status, for: configuration.appID)
  }

  private func publishMutationLifecycle(_ mutation: PendingMutation) async {
    let event: InstantMutationLifecycleEvent
    switch mutation.status {
    case .confirmed:
      guard mutation.provesServerAcceptance else { return }
      event = .serverAccepted(mutation)
    case .failed:
      event = .failed(mutation)
    case .pending:
      return
    }
    recordActorHop(.persistence)
    let observationID: String?
    do {
      observationID = try await persistence.mutationLifecyclePublicationIdentity(
        for: mutation.id
      )
    } catch {
      reportIssue(
        "Instant could not prove durable mutation lifecycle ownership for '\(mutation.id)': \(error)"
      )
      return
    }
    guard let observationID else { return }
    recordActorHop(.observers)
    await mutationLifecycleObservers.publish(event, for: observationID)
  }

  private func persistedConnectionState() async throws -> InstantConnectionState {
    recordActorHop(.persistence)
    return try await persistence.loadMetadataValue(key: connectionStateMetadataKey)
      .flatMap(InstantConnectionState.init(rawValue:))
      ?? .opened
  }

  private func saveOpenedConnectionMetadataWithGateHeld() async throws {
    forgetConnectionStatusInputs()
    let keys = connectionStatusKeys
    let now = configuration.now()
    try await withPersistence { persistence in
      try Self.saveConnectionMetadata(.opened, lastErrorMessage: nil, in: persistence, keys: keys, now: now)
    }
  }

  /// ``saveOpenedConnectionMetadataWithGateHeld()`` and a read of the status it changed, in one persistence turn,
  /// then the publish (#403). A failed read throws, as the separate publish did.
  private func saveOpenedConnectionMetadataPublishingStatusWithGateHeld() async throws
    -> InstantConnectionStatus
  {
    forgetConnectionStatusInputs()
    let keys = connectionStatusKeys
    let now = configuration.now()
    let inputs = try await withPersistence { persistence in
      try Self.saveConnectionMetadata(.opened, lastErrorMessage: nil, in: persistence, keys: keys, now: now)
      return try Self.connectionStatusInputs(
        in: persistence,
        keys: keys,
        knownPendingMutationCount: nil
      )
    }
    return await publishConnectionStatus(from: inputs)
  }

  private func saveClosedConnectionMetadataWithGateHeld() async throws {
    forgetConnectionStatusInputs()
    let keys = connectionStatusKeys
    let now = configuration.now()
    try await withPersistence { persistence in
      try Self.saveConnectionMetadata(.closed, lastErrorMessage: nil, in: persistence, keys: keys, now: now)
    }
  }

  /// Stores `.errored` with `error` as the last error and as the failure it is (#2037), which keeps the start of the
  /// failures before it since the connection was last open. Returns the failure as stored.
  @discardableResult
  private func saveErroredConnectionMetadataWithGateHeld(error: any Error) async throws -> InstantConnectionFailure {
    forgetConnectionStatusInputs()
    let keys = connectionStatusKeys
    let now = configuration.now()
    let message = String(describing: error)
    let failure = InstantConnectionFailure(classifying: error, atMilliseconds: now.milliseconds)
    return try await withPersistence { persistence in
      let earlier = try persistence.loadMetadataValue(key: keys.connectionFailure)
        .flatMap(InstantConnectionFailure.init(storedJSON:))
      let kept = failure.continuing(earlier)
      try Self.saveConnectionMetadata(
        .errored,
        lastErrorMessage: message,
        failure: kept,
        in: persistence,
        keys: keys,
        now: now
      )
      return kept
    }
  }

  /// Writes the stored connection state, then its last error and its failure (each deleted when there is none), in
  /// one persistence turn (#403, #2037).
  private static func saveConnectionMetadata(
    _ state: InstantConnectionState,
    lastErrorMessage: String?,
    failure: InstantConnectionFailure? = nil,
    in persistence: isolated SQLitePersistenceStore,
    keys: InstantConnectionStatusKeys,
    now: InstantTimestamp
  ) throws {
    try persistence.saveMetadataValue(state.rawValue, key: keys.connectionState, updatedAt: now)
    if let lastErrorMessage {
      try persistence.saveMetadataValue(
        lastErrorMessage,
        key: keys.connectionLastError,
        updatedAt: now
      )
    } else {
      try persistence.deleteMetadataValue(key: keys.connectionLastError)
    }
    if let failure = failure?.storedJSON {
      try persistence.saveMetadataValue(failure, key: keys.connectionFailure, updatedAt: now)
    } else {
      try persistence.deleteMetadataValue(key: keys.connectionFailure)
    }
  }

  /// Stores a failure of the configured mutation transport, which an explicit flush meets, as the connection's error;
  /// the flush's next success stores `.opened` again. A live operation's own failure is not the connection's
  /// (``recordLiveOperationFailure(_:category:event:message:)``, #1024).
  private func recordMutationTransportFailure(_ error: Error) async {
    guard Self.callerOwnsLiveSessionFailure(error) else { return }
    await operationGate.enter()
    do {
      try await saveErroredConnectionMetadataWithGateHeld(error: error)
      await operationGate.leave()
    } catch {
      await operationGate.leave()
    }
  }

  /// Internal send markers preserve operation failure while assigning the
  /// connection transition to the exact receiver (or a newer generation).
  private static func callerOwnsLiveSessionFailure(_ error: Error) -> Bool {
    !(error is InstantSupersededLiveSessionSend)
      && !(error is InstantReceiverOwnedLiveSessionSendFailure)
  }

  /// Logs one live operation's own failure: a query's encoding, registration or removal, a stream reader's
  /// registration or removal, or a share observation's (#1024).
  ///
  /// The failure is that operation's, so it leaves the connection's state alone. These failures used to be stored as
  /// the connection's error, and nothing rewrote it while the socket stayed open: one failed query left the consuming
  /// app's builds 114 to 116 reading `.errored` for hours while the server accepted every write. Upstream
  /// `Reactor.js` sets `ERRORED` only when `init` fails. The socket's own failures still reach the state, through
  /// `scheduleReconnect` and `connectLiveSession`; a cancellation is the caller's, and a send failure the receiver
  /// owns is the receiver's to report.
  private func recordLiveOperationFailure(
    _ error: Error,
    category: String,
    event: String,
    message: String
  ) {
    guard Self.callerOwnsLiveSessionFailure(error), !(error is CancellationError) else { return }
    InstantDiagnostics.shared.record(
      error: error,
      subsystem: "instant-swift-data-core",
      category: category,
      event: event,
      message: message,
      metadata: ["appID": configuration.appID]
    )
  }

  /// A row without SQLite-owned preparation authority is a local persistence
  /// repair condition, not a network failure. Reconnecting can only replay the
  /// same unsafe refresh and burn battery; keep the exact error durable until
  /// an operator or app-owned repair explicitly rebuilds local persistence.
  private static func requiresManualOptimisticEffectRecovery(_ error: Error) -> Bool {
    guard let error = error as? InstantError else { return false }
    return error.code == .persistenceFailed
      && error.localMutationDisposition == .retainedUnknown
  }

  /// Stops local delivery on a durable receipt-authority blocker. This is not
  /// a network backoff condition: retrying cannot establish whether the
  /// unknown mutation reached the server.
  private func suspendDeliveryForManualOptimisticEffectRecovery(_ error: Error) async {
    await configuration.onManualSynchronizationBlockerBeforeConnectionGateForTesting?()
    var enteredConnectionGate = false
    var enteredOperationGate = false
    do {
      try await connectionGate.enterUnlessCancelled(
        operation: "persist manual synchronization blocker"
      )
      enteredConnectionGate = true
      try await enterOperationGateUnlessCancelled(
        operation: "persist manual synchronization blocker"
      )
      enteredOperationGate = true
      if try await persistedConnectionState() == .closed {
        await leaveOperationGate()
        enteredOperationGate = false
        await connectionGate.leave()
        return
      }
      try await saveErroredConnectionMetadataWithGateHeld(error: error)
      _ = try await publishConnectionStatusWithGateHeld()
      await leaveOperationGate()
      enteredOperationGate = false
      await connectionGate.leave()
      enteredConnectionGate = false
    } catch {
      if enteredOperationGate {
        await leaveOperationGate()
      }
      if enteredConnectionGate {
        await connectionGate.leave()
      }
    }
    await mutationDeliveryPump.suspend()
  }

  private func handleLiveSessionFailure(_ error: Error) async {
    InstantNetworkRouteMeter.shared.socketClosed()
    do {
      _ = try await releaseAutomaticOutboxClaimsForDisconnectedSession()
    } catch is CancellationError {
      return
    } catch {
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "outbox",
        event: "outbox.mutation.disconnected-claim-release-failed",
        message: "Instant could not release durable mutation claims after the live session ended.",
        metadata: ["appID": configuration.appID]
      )
    }
    guard !Task.isCancelled else { return }
    await scheduleReconnect(
      after: error,
      event: "connection.receive-loop-failed",
      message: "Instant live receive loop ended with an error."
    )
  }

  @discardableResult
  private func releaseAutomaticOutboxClaimsForDisconnectedSession() async throws
    -> Set<String>
  {
    try await enterOperationGateUnlessCancelled(
      operation: "release automatic outbox claims for disconnected session"
    )
    do {
      let released = try await releaseAutomaticOutboxClaimsWithGateHeld()
      await leaveOperationGate()
      return released
    } catch {
      await leaveOperationGate()
      throw error
    }
  }

  /// The operation gate orders durable claim release against the next pump
  /// admission. Once a socket is known dead, none of its claims may survive
  /// into the replacement session or wait for their old five-second lease.
  @discardableResult
  private func releaseAutomaticOutboxClaimsWithGateHeld() async throws -> Set<String> {
    recordActorHop(.persistence)
    let release = try await persistence.releaseAutomaticOutboxClaims(
      claimantID: automaticDeliveryClaimantID
    )
    // Parked refusals held claims of this socket; the next connection offers those writes again.
    if await parkedRefusals.removeAll() {
      await scheduleParkedRefusalServerResultWake()
    }
    await scheduleLiveMutationDeadlineWake(
      at: release.nextClaimDeadlineMilliseconds
    )
    recordActorHop(.liveSession)
    await liveSession.releaseMutationReservations(
      release.mutationIDs,
      timedOut: false
    )
    recordActorHop(.outbox)
    for mutationID in release.mutationIDs {
      await outbox.remove(id: mutationID)
    }
    return release.mutationIDs
  }

  /// Resolves the refusals parked behind covering writes once those are answered (library-78, item 3), or waiting for a
  /// server result once one arrives or the wait ends (#441): superseded when the covering writes were accepted and the
  /// server's results show the rest, or recorded as the server's original refusal when a covering write failed or the
  /// wait ended without a result that shows the write's values.
  private func resolveParkedRefusalsIfNeeded() async {
    guard await !parkedRefusals.isEmpty else { return }
    let now = configuration.now().milliseconds
    var queriesOweAnAnswer: Bool?
    for (mutationID, parked) in await parkedRefusals.snapshot.sorted(by: { $0.key < $1.key }) {
      // A refusal waiting for a server result keeps waiting only while this socket still owes the first answer to a
      // registered query and the wait has not ended (#441).
      var waitsForServerResult = false
      if let deadline = parked.serverResultDeadlineMilliseconds, now < deadline {
        if queriesOweAnAnswer == nil {
          queriesOweAnAnswer = await liveQueriesStillOweAnAnswerOnThisSocket()
        }
        waitsForServerResult = queriesOweAnAnswer == true
      }
      do {
        try await enterOperationGateUnlessCancelled(operation: "resolve a parked refusal")
        let resolution: InstantRefusedWriteResolution
        do {
          recordActorHop(.persistence)
          resolution = try await persistence.resolveParkedRefusal(
            id: mutationID,
            claimantID: automaticDeliveryClaimantID,
            claimToken: parked.claimToken,
            serverResults: InstantServerResultCheck(
              processedTransactionIDKey: processedTransactionIDMetadataKey,
              waitsForServerResult: waitsForServerResult
            )
          )
          if case let .superseded(mutation, _, _) = resolution {
            recordActorHop(.outbox)
            await outbox.remove(id: mutation.id)
            _ = try? await publishConnectionStatusWithGateHeld()
            await publishMutationLifecycle(mutation)
          }
          await leaveOperationGate()
        } catch {
          await leaveOperationGate()
          throw error
        }
        switch resolution {
        case let .superseded(_, coveringIDs, serverResultSlotCount):
          await parkedRefusals.remove(mutationID)
          await liveSession.forgetEarlierOffers(of: mutationID)
          InstantDiagnostics.shared.record(
            .notice,
            subsystem: "instant-swift-data-core",
            category: "outbox",
            event: "outbox.mutation.refusal-superseded",
            message: serverResultSlotCount > 0
              ? "A parked refusal resolved: the server's results show the values it set, and accepted later writes of this device cover the rest, so it is accepted, not failed."
              : "A parked refusal resolved: the later writes that cover it were accepted, so it is accepted, not failed.",
            metadata: [
              "mutationID": mutationID,
              "coveringMutationIDs": coveringIDs.prefix(12).joined(separator: ","),
              "serverResultSlotCount": String(serverResultSlotCount),
            ],
            correlationID: mutationID
          )
        case .notCovered:
          await parkedRefusals.remove(mutationID)
          InstantDiagnostics.shared.record(
            .error,
            subsystem: "instant-swift-data-core",
            category: "outbox",
            event: "outbox.mutation.server-error-terminal",
            message: parked.serverResultDeadlineMilliseconds == nil
              ? "A parked refusal stands: a later write that covered it did not land."
              : "A parked refusal stands: no result from the server shows the values it set, though the server answered this connection's live queries or the wait ended, and no accepted later write of this device covers them.",
            metadata: [
              "mutationID": mutationID,
              "errorMessage": parked.failure.message,
              "serverTraceID": parked.error.traceID ?? "",
              "refusalKind": "replay",
            ],
            correlationID: mutationID
          )
          await recordRefusedWrite(mutationID: mutationID, error: parked.error, refusalKind: "replay")
          _ = try await failClaimedMutation(
            id: mutationID,
            failure: parked.failure,
            requiredClaimToken: parked.claimToken,
            recordsConnectionFailure: false
          )
          await liveSession.forgetEarlierOffers(of: mutationID)
        case .stale:
          await parkedRefusals.remove(mutationID)
        case .heldBehindPendingWrites:
          // Only covering writes in flight remain to answer; their answers resolve it, not the wait's end.
          await parkedRefusals.stopWaitingForServerResult(mutationID, claimToken: parked.claimToken)
          continue
        case .awaitingServerResult:
          continue
        }
      } catch {
        InstantDiagnostics.shared.record(
          error: error,
          subsystem: "instant-swift-data-core",
          category: "outbox",
          event: "outbox.mutation.parked-refusal-resolution-failed",
          message: "Could not resolve a parked refusal; it stays parked until the next answer.",
          metadata: ["mutationID": mutationID],
          correlationID: mutationID
        )
      }
    }
    await scheduleParkedRefusalServerResultWake()
  }

  /// Whether the open socket still owes the first answer to a registered live query (#441): until the server has
  /// answered every one, a result that shows a refused re-send's values may still come. A refused re-send arrives
  /// with the re-sent backlog, often before the connection's add-query answers.
  private func liveQueriesStillOweAnAnswerOnThisSocket() async -> Bool {
    recordActorHop(.liveSession)
    for key in await liveSession.activeQueryKeys() {
      recordActorHop(.liveSession)
      if await !liveSession.isAnsweredOnCurrentSocket(key: key) { return true }
    }
    return false
  }

  /// Wakes at the earliest end of a parked refusal's wait for a server result (#441), or cancels the wake when none
  /// waits.
  private func scheduleParkedRefusalServerResultWake() async {
    await parkedRefusalServerResultWake.request(
      deadlineMilliseconds: await parkedRefusals.earliestServerResultDeadlineMilliseconds,
      now: configuration.now,
      sleep: configuration.liveMutationDeadlineSleep
    ) { [weak self] in
      await self?.resolveParkedRefusalsIfNeeded()
    }
  }

  /// Logs the refused write's own values, read before the failure is recorded so the log never depends on how the
  /// failure resolves (a stale claim or a concurrent resolution returns no mutation).
  private func recordRefusedWrite(
    mutationID: String,
    error: InstantLiveErrorMessage,
    refusalKind: String
  ) async {
    recordActorHop(.persistence)
    let refusedMutation = try? await persistence.outboxMutationForDiagnostics(id: mutationID)
    InstantDiagnostics.shared.record(
      .error,
      subsystem: "instant-swift-data-core",
      category: "outbox",
      event: "outbox.mutation.refused-write",
      message:
        "The write the server refused, by namespace, entity, attribute, and value. Compare its stamps with the row's current values to name the rule.",
      metadata: InstantMutationRefusal(hint: error.hint, transaction: refusedMutation?.transaction)
        .metadata
        .merging([
          "mutationID": mutationID,
          "refusalKind": refusalKind,
          "createdAtMilliseconds": refusedMutation.map { String($0.createdAt.milliseconds) } ?? "",
        ]) { current, _ in current },
      correlationID: mutationID
    )
  }

  /// A server refusal of a write that later writes of this device cover is not a failure (library-78, item 3), nor is
  /// the refusal of a re-send whose values the server's own results show (#441).
  ///
  /// Michael, verbatim: "I want to know why rights are refused in the first place? I don't think they really should
  /// be". A write offered again after its first offer was applied is refused by Scribe's `validUpdate` rule
  /// (`newData.updatedAtMs >= data.updatedAtMs`) when a newer write of the same row reached the server first, yet the
  /// server holds a newer value for every slot it sets. Covered by accepted writes: resolved as accepted now. Covered
  /// by writes in flight: held, and resolved by their answers. Upstream `Reactor.js` drops every refused mutation as
  /// an error (`_handleMutationError`); Swift keeps refusals it cannot explain as failures, as before.
  ///
  /// Recording 040 (#441), Michael verbatim: "And then I got a not synced, instant refused one change to this
  /// recording". The re-sent capture gaps were refused although production holds them: the first offer was applied
  /// and only its answer was lost with the socket, and no later write of the device set the gaps. So for a re-send,
  /// a slot that a result the server sent since the write was created shows with the write's value counts as covered
  /// too. When no result shows a slot yet and the connection still owes the first answer to a registered query, the
  /// re-send waits, parked, for those answers; the refusal stands once the server has answered them all without one
  /// that shows the value, or `refusedReSendServerResultWaitMilliseconds` ends. A first offer's refusal is the
  /// server's verdict on the write itself and still fails.
  private func resolveRefusedWriteIfCovered(
    id mutationID: String,
    claimToken: String,
    error: InstantLiveErrorMessage
  ) async throws -> Bool {
    recordActorHop(.liveSession)
    let isReplay = await liveSession.mayHaveAppliedAnEarlierOffer(of: mutationID)
    var waitsForServerResult = false
    if isReplay, configuration.refusedReSendServerResultWaitMilliseconds > 0 {
      waitsForServerResult = await liveQueriesStillOweAnAnswerOnThisSocket()
    }
    try await enterOperationGateUnlessCancelled(operation: "resolve a refused write that later writes cover")
    let resolution: InstantRefusedWriteResolution
    let now = configuration.now().milliseconds
    do {
      recordActorHop(.persistence)
      resolution = try await persistence.resolveRefusedWriteIfCovered(
        id: mutationID,
        claimantID: automaticDeliveryClaimantID,
        claimToken: claimToken,
        holdsBehindPendingWrites: isReplay,
        serverResults: isReplay
          ? InstantServerResultCheck(
            processedTransactionIDKey: processedTransactionIDMetadataKey,
            waitsForServerResult: waitsForServerResult
          )
          : nil,
        parkedDeadlineMilliseconds: now + Self.parkedRefusalDeadlineMilliseconds
      )
      switch resolution {
      case let .superseded(mutation, _, _):
        recordActorHop(.outbox)
        await outbox.remove(id: mutation.id)
        _ = try? await publishConnectionStatusWithGateHeld()
        await publishMutationLifecycle(mutation)
      case .heldBehindPendingWrites:
        await parkedRefusals.park(
          mutationID,
          claimToken: claimToken,
          failure: Self.mutationFailure(from: error),
          error: error,
          serverResultDeadlineMilliseconds: nil
        )
      case .awaitingServerResult:
        await parkedRefusals.park(
          mutationID,
          claimToken: claimToken,
          failure: Self.mutationFailure(from: error),
          error: error,
          serverResultDeadlineMilliseconds: now + configuration.refusedReSendServerResultWaitMilliseconds
        )
      case .notCovered, .stale:
        break
      }
      await leaveOperationGate()
    } catch {
      await leaveOperationGate()
      throw error
    }
    switch resolution {
    case let .superseded(_, coveringIDs, serverResultSlotCount):
      await liveSession.forgetEarlierOffers(of: mutationID)
      await mutationServerErrorBackoff.recordVerdict(on: mutationID)
      InstantDiagnostics.shared.record(
        .notice,
        subsystem: "instant-swift-data-core",
        category: "outbox",
        event: "outbox.mutation.refusal-superseded",
        message: serverResultSlotCount > 0
          ? "The server refused a re-sent write whose values its own results already show, with any other slot covered by accepted later writes of this device; it is resolved as accepted, not failed."
          : "The server refused a write that later accepted writes of this device cover; it is resolved as accepted, not failed.",
        metadata: [
          "mutationID": mutationID,
          "coveringMutationIDs": coveringIDs.prefix(12).joined(separator: ","),
          "serverResultSlotCount": String(serverResultSlotCount),
          "errorMessage": error.message,
          "serverTraceID": error.traceID ?? "",
        ],
        correlationID: mutationID
      )
      await startLiveMutationDeliveryIfNeeded()
      return true
    case let .heldBehindPendingWrites(coveringIDs):
      InstantDiagnostics.shared.record(
        .info,
        subsystem: "instant-swift-data-core",
        category: "outbox",
        event: "outbox.mutation.refusal-parked",
        message:
          "The server refused a re-sent write that later writes not answered yet cover; it keeps its claim, parked, until they are answered, and is not failed.",
        metadata: [
          "mutationID": mutationID,
          "coveringMutationIDs": coveringIDs.prefix(12).joined(separator: ","),
          "errorMessage": error.message,
          "serverTraceID": error.traceID ?? "",
        ],
        correlationID: mutationID
      )
      // A refusal is the server's verdict, not a stall (#2028): after a transient error delivery offers one write at a
      // time, and this parked write holds its claim, so the write that covers it would never go out.
      await mutationServerErrorBackoff.recordVerdict(on: mutationID)
      await startLiveMutationDeliveryIfNeeded()
      return true
    case let .awaitingServerResult(coveringIDs):
      InstantDiagnostics.shared.record(
        .info,
        subsystem: "instant-swift-data-core",
        category: "outbox",
        event: "outbox.mutation.refusal-awaiting-server-result",
        message:
          "The server refused a re-sent write whose first offer may have been applied; it keeps its claim, parked, until a result from the server shows the values it set, and fails only if none does before the wait ends.",
        metadata: [
          "mutationID": mutationID,
          "coveringMutationIDs": coveringIDs.prefix(12).joined(separator: ","),
          "waitMilliseconds": String(configuration.refusedReSendServerResultWaitMilliseconds),
          "errorMessage": error.message,
          "serverTraceID": error.traceID ?? "",
        ],
        correlationID: mutationID
      )
      await scheduleParkedRefusalServerResultWake()
      await mutationServerErrorBackoff.recordVerdict(on: mutationID)
      await startLiveMutationDeliveryIfNeeded()
      return true
    case .notCovered, .stale:
      return false
    }
  }

  /// How long a parked refusal's claim waits for the covering writes' answers before it expires as an
  /// acknowledgement timeout and the write is offered again.
  private static let parkedRefusalDeadlineMilliseconds: Int64 = 10 * 60 * 1_000

  /// Keeps the socket when the server answers a write with a transient error, and offers the write again on it
  /// after a growing, jittered backoff (#376).
  ///
  /// A stalled server answers every write with 500 `operation-timed-out`. Swift used to release every claim and
  /// close the socket for it, so each reconnect re-sent init, every query, and the same write, and got the same
  /// 500: 36 reconnects and 324 add-queries in 12 s in the companion harness. The socket is healthy, so only this
  /// write's claim is released. Delivery pauses for the backoff of the write's consecutive failures, then probes with
  /// one write at a time until the server accepts one. The other writes in flight keep their claims and answers.
  ///
  /// Upstream `Reactor.js` `_handleMutationError` drops the mutation and keeps the socket. Swift keeps the socket too,
  /// but retries the durable write rather than losing it. The server may have applied a timed-out write, so its later
  /// refusal is classified as a replay.
  private func retryMutationAfterTransientServerError(
    id mutationID: String,
    claimToken: String,
    error: InstantLiveErrorMessage
  ) async throws {
    try await enterOperationGateUnlessCancelled(
      operation: "retry a write after a transient server error"
    )
    let released: Bool
    do {
      recordActorHop(.persistence)
      released = try await persistence.releaseAutomaticOutboxClaim(
        id: mutationID,
        claimantID: automaticDeliveryClaimantID,
        claimToken: claimToken
      )
      if released {
        recordActorHop(.outbox)
        await outbox.remove(id: mutationID)
      }
      await leaveOperationGate()
    } catch {
      await leaveOperationGate()
      throw error
    }
    recordActorHop(.liveSession)
    await liveSession.recordInconclusiveAnswer(to: mutationID)
    guard released else {
      InstantDiagnostics.shared.record(
        .debug,
        subsystem: "instant-swift-data-core",
        category: "outbox",
        event: "outbox.mutation.server-error-stale-claim",
        message: "Ignored a transient mutation error after this socket lost its durable delivery claim.",
        metadata: ["mutationID": mutationID, "errorMessage": error.message],
        correlationID: mutationID
      )
      return
    }
    let now = configuration.now().milliseconds
    let retry = await mutationServerErrorBackoff.recordFailure(
      of: mutationID,
      now: now,
      policy: configuration.liveServerErrorRetryPolicy,
      notBeforeMilliseconds: now + Int64(clamping: Self.serverRetryFloorMilliseconds(error, now: now))
    )
    InstantDiagnostics.shared.record(
      .warning,
      subsystem: "instant-swift-data-core",
      category: "outbox",
      event: "outbox.mutation.server-error-retry-scheduled",
      message: "The server answered a write with a transient error; the socket stays open and the write is offered again after a backoff.",
      metadata: [
        "mutationID": mutationID,
        "attempt": String(retry.attempt),
        "delayMilliseconds": String(retry.delayMilliseconds),
        "deliveryResumesAtMilliseconds": String(retry.resumesAtMilliseconds),
        "errorMessage": error.message,
        "serverStatus": error.status.map(String.init) ?? "",
        "serverType": error.type ?? "",
        "serverTraceID": error.traceID ?? "",
      ],
      correlationID: mutationID
    )
    await configuration.onServerErrorRetryScheduledForTesting?(
      .mutation(mutationID),
      retry.attempt,
      retry.delayMilliseconds
    )
    await scheduleLiveMutationDeadlineWake(at: retry.resumesAtMilliseconds)
  }

  // MARK: - The live socket's route (#1237)

  /// An attempt that asked for a route that is not expensive failed to open: the next one may use any network on this
  /// path until the preference's backoff ends, so a device whose only working route is cellular still connects.
  private func recordNonexpensiveSocketRouteFailed(_ error: Error, monitor: InstantNetworkPathMonitor) {
    monitor.recordNonexpensiveRouteRefused(now: configuration.liveRouteNow())
    InstantNetworkRouteMeter.shared.recordRefusal()
    InstantDiagnostics.shared.record(
      .notice,
      subsystem: "instant-swift-data-core",
      category: "connection",
      event: "connection.nonexpensive-route-failed",
      message:
        "The live socket could not open on a route that is not expensive; the next attempt may use any network.",
      metadata: [
        "appID": configuration.appID,
        "path": monitor.routeMark.path.logDescription,
        "errorDescription": (error as? InstantError)?.userFacingSummary ?? String(describing: error),
      ]
    )
  }

  /// Starts the route watcher for a socket that opened allowing expensive networks, and stops the one an earlier socket
  /// left; a socket that opened on a route that is not expensive needs none: the system keeps it off cellular.
  ///
  /// The watcher holds the live session, the clock and the sleep, not the runtime: it may wait for hours, and the move
  /// it schedules reaches the runtime weakly.
  private func watchLiveRouteIfNeeded(_ route: InstantLiveRouteOpening) async {
    _ = liveRouteWatcherOwner.requestStop()
    liveRouteWatcherOwner.resume()
    guard !route.asksForNonexpensiveRoute else { return }
    let sessionID = await liveSession.currentSessionID
    let watch = InstantLiveRouteWatch(
      route: route,
      sessionID: sessionID,
      liveSession: liveSession,
      lastMove: lastLiveRouteMove,
      now: configuration.liveRouteNow,
      sleep: configuration.liveRouteSleep,
      move: { [weak self] reason, opened, now in
        await self?.scheduleLiveSessionMove(reason: reason, opened: opened, now: now)
      }
    )
    liveRouteWatcherOwner.start(priority: configuration.liveSyncTaskPriority, restartIfRunning: true) {
      await watch.run()
    }
  }

  /// Whether a route watcher waits for a route that is not expensive (#1237).
  func liveRouteWatcherIsRunningForTesting() -> Bool {
    !liveRouteWatcherOwner.isIdle
  }

  /// The open live session's server id, or nil while none is open (#1237).
  func liveSessionIDForTesting() async -> String? {
    await liveSession.currentSessionID
  }

  /// Replaces the open socket through the reconnect controller, as a failure would, but records no error: the outbox,
  /// queries, rooms and streams resume as on any reconnect, and the new attempt asks for a route that is not expensive.
  /// Ordered against explicit close by the connection gate, as ``scheduleReconnect(after:event:message:replacesOpenSession:)``.
  private func scheduleLiveSessionMove(
    reason: InstantLiveRouteMoveReason,
    opened: InstantNetworkRouteMark,
    now: InstantNetworkRouteMark
  ) async {
    do {
      try await connectionGate.enterUnlessCancelled(operation: "move the live socket to a route that is not expensive")
    } catch {
      return
    }
    let isClosed: Bool
    do {
      try await enterOperationGateUnlessCancelled(operation: "move the live socket to a route that is not expensive")
      isClosed = (try? await persistedConnectionState()) == .closed
      await leaveOperationGate()
    } catch {
      await connectionGate.leave()
      return
    }
    guard !isClosed else {
      await connectionGate.leave()
      return
    }
    let movedAt = configuration.liveRouteNow()
    lastLiveRouteMove.withLock { $0 = movedAt }
    InstantNetworkRouteMeter.shared.recordMove()
    InstantDiagnostics.shared.record(
      .notice,
      subsystem: "instant-swift-data-core",
      category: "network",
      event: "network.path-reconnect",
      message:
        "The live socket opened allowing an expensive network (path then: \(opened.path.logDescription)); "
        + "it reconnects on a route that is not expensive (path now: \(now.path.logDescription)), because \(reason.logDescription).",
      metadata: [
        "appID": configuration.appID,
        "reason": reason.rawValue,
        "pathAtOpen": opened.path.logDescription,
        "path": now.path.logDescription,
      ]
    )
    await reconnectController.start(
      appID: configuration.appID,
      priority: configuration.liveSyncTaskPriority,
      sleep: configuration.liveReconnectSleep,
      networkPath: configuration.liveTransport?.networkPath ?? .alwaysSatisfied,
      reconnect: { [weak self] in
        guard let self else { throw CancellationError() }
        _ = try await self.connectLiveSession(reportsFailure: false, onlyIfNeeded: false)
      }
    )
    await connectionGate.leave()
  }

  /// Schedules one reconnect after `error`, with the controller's backoff.
  ///
  /// - Parameter replacesOpenSession: `true` when the session that still reports open is the one that failed: a
  ///   mutation send failed on it. Every other failure has already ended its session, so a session that is open when
  ///   the attempt runs opened after the failure, and the attempt reuses it instead of opening another (#296).
  ///   Upstream `_startSocket` closes an open previous transport, but it runs only from `_scheduleReconnect` and the
  ///   network listener, so it rarely meets a session this fresh. Swift has more connection paths (the delivery pump,
  ///   sign-in), and replacing a fresh session re-adds every query. In Recording 023 that meant another 26-37 s apply.
  /// The server rate-limited an operation on the open socket (#2037): the status says so, with the server's retry time,
  /// until the server answers an operation again (``endRateLimitIfAny()``). Every queued change stays queued.
  private func recordRateLimit(_ error: InstantLiveErrorMessage) {
    let failure = InstantConnectionFailure(rateLimitedBy: error, atMilliseconds: configuration.now().milliseconds)
    let began = rateLimit.withLock { current -> Bool in
      let began = current == nil
      current = failure.continuing(current)
      return began
    }
    InstantDiagnostics.shared.record(
      .warning,
      subsystem: "instant-swift-data-core",
      category: "connection",
      event: "connection.rate-limited",
      message: "Instant rate-limited this app; its changes stay queued and go out after the server's retry time.",
      metadata: [
        "appID": configuration.appID,
        "originalEventOp": error.originalEvent?.op ?? "",
        "serverStatus": error.status.map(String.init) ?? "",
        "serverType": error.type ?? "",
        "errorMessage": error.message,
        "retryAtMilliseconds": failure.retryAtMilliseconds.map(String.init) ?? "",
      ],
      correlationID: error.clientEventID
    )
    if began { republishConnectionStatusSoon() }
  }

  /// The server answered an operation: a rate limit it set has ended (#2037).
  private func endRateLimitIfAny() {
    let ended = rateLimit.withLock { current -> InstantConnectionFailure? in
      defer { current = nil }
      return current
    }
    guard let ended else { return }
    InstantDiagnostics.shared.record(
      .notice,
      subsystem: "instant-swift-data-core",
      category: "connection",
      event: "connection.rate-limit-ended",
      message: "Instant answered this app again after a rate limit.",
      metadata: [
        "appID": configuration.appID,
        "limitedForMilliseconds": String(configuration.now().milliseconds - ended.sinceMilliseconds),
      ]
    )
    republishConnectionStatusSoon()
  }

  /// Publishes the connection status after a change only this runtime's memory holds (a rate limit), in its own task:
  /// it takes the operation gate, which the frame that changed it may wait on.
  private func republishConnectionStatusSoon() {
    Task { [weak self] in
      guard let self else { return }
      do {
        try await self.enterOperationGateUnlessCancelled(operation: "publish the connection status")
      } catch {
        return
      }
      _ = try? await self.publishConnectionStatusWithGateHeld()
      await self.leaveOperationGate()
    }
  }

  /// How long the server said to wait before sending a rate-limited operation again, from `now`; zero for any other
  /// error, or a rate limit that gave no time (#2037).
  private static func serverRetryFloorMilliseconds(_ error: InstantLiveErrorMessage, now: Int64) -> UInt64 {
    guard InstantConnectionFailure.isRateLimit(status: error.status, type: error.type),
      let retryAt = InstantConnectionFailure.retryAtMilliseconds(hint: error.hint, nowMilliseconds: now)
    else { return 0 }
    return UInt64(max(0, retryAt - now))
  }

  /// A connection failure's log keys (#2037): the kind of failure and the network path when it was met, so a device's
  /// log says why changes stopped reaching Instant.
  private func connectionFailureMetadata(_ error: any Error) -> [String: String] {
    let failure = InstantConnectionFailure(classifying: error, atMilliseconds: configuration.now().milliseconds)
    var metadata = ["appID": configuration.appID, "failureKind": failure.kind.rawValue]
    if let path = configuration.liveTransport?.networkPath.monitor?.routeMark.path {
      metadata["path"] = path.logDescription
    }
    if let retryAt = failure.retryAtMilliseconds {
      metadata["retryAtMilliseconds"] = String(retryAt)
    }
    return metadata
  }

  private func scheduleReconnect(
    after error: Error,
    event: String,
    message: String,
    replacesOpenSession: Bool = false
  ) async {
    guard !Task.isCancelled else { return }
    if Self.requiresManualOptimisticEffectRecovery(error) {
      await suspendDeliveryForManualOptimisticEffectRecovery(error)
      return
    }
    InstantDiagnostics.shared.record(
      error: error,
      subsystem: "instant-swift-data-core",
      category: "connection",
      event: event,
      message: message,
      metadata: connectionFailureMetadata(error)
    )
    let recordsOnly = (error as? InstantError)?.operation == "process Instant stream file retries"
    // Order reconnect creation against explicit close. Whichever operation acquires this gate
    // first wins deterministically: close cancels a controller already created, while a later
    // scheduler sees `.closed` and returns without overwriting it or starting a new controller.
    do {
      try await connectionGate.enterUnlessCancelled(operation: "schedule live reconnect")
    } catch is CancellationError {
      return
    } catch {
      return
    }
    var enteredOperationGate = false
    var shouldReconnect = false
    do {
      try await enterOperationGateUnlessCancelled(operation: "schedule live reconnect")
      enteredOperationGate = true
      if try await persistedConnectionState() == .closed {
        await leaveOperationGate()
        enteredOperationGate = false
        await connectionGate.leave()
        return
      }
      shouldReconnect = !recordsOnly
      // #2037: the failure's cause is stored with it, and the next status carries it (a failed reconnect attempt
      // publishes one). Not published here: upstream `Reactor.js` sets CLOSED for a dropped socket and ERRORED only for
      // a failed `init`, so an observer sees a drop as closed, not as an error, while the reconnect runs
      // (`upstreamPythonSubscriptionPostInitFailureSilentlyRetriesAndResubscribes`).
      try await saveErroredConnectionMetadataWithGateHeld(error: error)
      await leaveOperationGate()
      enteredOperationGate = false
    } catch is CancellationError {
      if enteredOperationGate {
        await leaveOperationGate()
      }
      await connectionGate.leave()
      return
    } catch {
      if enteredOperationGate {
        await leaveOperationGate()
      }
    }
    if shouldReconnect {
      await reconnectController.start(
        appID: configuration.appID,
        priority: configuration.liveSyncTaskPriority,
        sleep: configuration.liveReconnectSleep,
        networkPath: configuration.liveTransport?.networkPath ?? .alwaysSatisfied,
        reconnect: { [weak self] in
          guard let self else { throw CancellationError() }
          _ = try await self.connectLiveSession(
            reportsFailure: false,
            onlyIfNeeded: !replacesOpenSession
          )
        }
      )
    }
    await connectionGate.leave()
  }

  private func handleLiveServerEvent(
    _ event: InstantLiveServerEvent,
    serverAttributes: [InstantLiveJSONValue],
    mutationClaimToken: String?
  ) async throws {
    InstantDiagnostics.shared.record(
      .debug,
      subsystem: "instant-swift-data-core",
      category: "transport",
      event: "websocket.event-received",
      message: "Received an Instant WebSocket event.",
      metadata: [
        "appID": configuration.appID,
        "op": event.op,
        "serverAttributeCount": String(serverAttributes.count),
      ]
    )
    switch event {
    case let .addQueryOK(queryOK):
      connectionHealthRecorder.recordServerResult(at: configuration.now().date)
      endRateLimitIfAny()
      guard let query = queryOK.query else {
        throw InstantError(
          code: .decodeFailed,
          operation: "apply Instant live query result",
          message: "add-query-ok must include q.",
          recovery: "Inspect the canonical Instant add-query-ok payload."
        )
      }
      let registrationKey = try InstantLiveQueryEncoder.registrationKey(for: query)
      // #696: a read of the server's own rows takes this answer's rows as they came, before they join this device's view.
      serverAnswerCaptures.offer(
        key: registrationKey,
        answer: InstantServerAnswerCaptures.Answer(
          result: queryOK.result,
          serverAttributes: serverAttributes,
          processedTransactionID: queryOK.processedTransactionID
        )
      )
      // #654, #932: the answer of a one-shot query that ended before it landed (it waited past its 5 s, or was
      // cancelled) is not applied: no query wants its facts, and the next prune would drop them again. On build 121 the
      // whole $files list's answer, about 27 MB, landed that way once a minute: a server apply held the operation gate
      // 2.3-5.8 s for it and the prune 3.8-6.0 s to drop it. Upstream `Reactor.js` keeps an add-query-ok's result only
      // for a query `querySubs` still holds. An answer for a query this runtime never registered is applied as before.
      if await !liveSession.activeQueryKeys().contains(registrationKey),
        await endedOneShotQueries.contains(registrationKey)
      {
        InstantDiagnostics.shared.record(
          .info,
          subsystem: "instant-swift-data-core",
          category: "query",
          event: "query.answer-dropped",
          message: "Dropped a live query's answer that landed after its query ended.",
          metadata: ["registrationKey": registrationKey]
        )
        // A refused re-send waiting for this connection's answers may resolve or stand now (#441).
        await resolveParkedRefusalsIfNeeded()
        return
      }
      guard !queryOK.result.isEmpty else {
        await recordLiveQueryAnswered(key: registrationKey)
        await liveQueryAcknowledgements.record(key: registrationKey)
        // A refused re-send waiting for this connection's answers may resolve or stand now (#441).
        await resolveParkedRefusalsIfNeeded()
        return
      }
      guard let processedTransactionID = queryOK.processedTransactionID?.nilIfEmpty else {
        throw InstantError(
          code: .decodeFailed,
          operation: "apply Instant live query result",
          message: "A non-empty add-query-ok must include processed-tx-id.",
          recovery: "Inspect the canonical Instant add-query-ok payload."
        )
      }
      try await applyLiveRefresh(
        InstantLiveRefreshOK(
          clientEventID: nil,
          processedTransactionID: processedTransactionID,
          attrs: serverAttributes,
          computations: [
            .object([
              "instaql-query": query,
              "instaql-result": .array(queryOK.result),
            ])
          ]
        )
      )
      // Answered before acknowledged: a queryOnce that sees this acknowledgement also sees the answer, and answers
      // from the device instead of waiting on the socket (library-78 item 7).
      await recordLiveQueryAnswered(key: registrationKey)
      await liveQueryAcknowledgements.record(key: registrationKey)
      // A refused re-send waiting for this connection's answers may resolve or stand now (#441).
      await resolveParkedRefusalsIfNeeded()

    case let .addQueryExists(queryOK):
      guard let query = queryOK.query else {
        throw InstantError(
          code: .decodeFailed,
          operation: "acknowledge existing Instant live query",
          message: "add-query-exists must include q.",
          recovery: "Inspect the canonical Instant add-query-exists payload."
        )
      }
      let registrationKey = try InstantLiveQueryEncoder.registrationKey(for: query)
      await recordLiveQueryAnswered(key: registrationKey)
      await liveQueryAcknowledgements.record(key: registrationKey)
      // A refused re-send waiting for this connection's answers may resolve or stand now (#441).
      await resolveParkedRefusalsIfNeeded()

    case let .refreshOK(refreshOK):
      connectionHealthRecorder.recordServerResult(at: configuration.now().date)
      endRateLimitIfAny()
      try await applyLiveRefresh(
        InstantLiveRefreshOK(
          clientEventID: refreshOK.clientEventID,
          processedTransactionID: refreshOK.processedTransactionID,
          attrs: refreshOK.attrs.isEmpty ? serverAttributes : refreshOK.attrs,
          computations: refreshOK.computations,
          attrsHash: refreshOK.attrsHash
        )
      )
      if !refreshOK.attrs.isEmpty, let hash = refreshOK.attrsHash, !hash.isEmpty {
        await saveCachedServerAttributes(
          InstantRuntimeLiveSession.CachedServerAttributes(hash: hash, attrs: refreshOK.attrs)
        )
      }
      // A refused re-send waiting for a result that shows its values may resolve now (#441).
      await resolveParkedRefusalsIfNeeded()

    case let .transactOK(transactOK):
      guard let clientEventID = transactOK.clientEventID?.nilIfEmpty,
        let transactionID = transactOK.transactionID?.nilIfEmpty
      else {
        InstantDiagnostics.shared.record(
          .error,
          subsystem: "instant-swift-data-core",
          category: "outbox",
          event: "outbox.mutation.transact-ok-malformed",
          message: "Received transact-ok without client-event-id or tx-id.",
          metadata: [
            "clientEventIDPresent": String(transactOK.clientEventID?.nilIfEmpty != nil),
            "transactionIDPresent": String(transactOK.transactionID?.nilIfEmpty != nil),
          ]
        )
        throw InstantError(
          code: .decodeFailed,
          operation: "confirm Instant live transaction",
          message: "transact-ok must include client-event-id and tx-id.",
          recovery: "Inspect the canonical Instant transact-ok payload."
        )
      }
      InstantDiagnostics.shared.record(
        .debug,
        subsystem: "instant-swift-data-core",
        category: "outbox",
        event: "outbox.mutation.transact-ok",
        message: "Server acknowledged an outbox mutation (transact-ok).",
        metadata: [
          "mutationID": clientEventID,
          "serverTransactionID": transactionID,
        ],
        correlationID: clientEventID
      )
      connectionHealthRecorder.recordServerAcknowledgement(at: configuration.now().date)
      endRateLimitIfAny()
      _ = try await acceptMutationIfPresent(
        id: clientEventID,
        serverTransactionID: transactionID,
        claimToken: mutationClaimToken
      )
      await mutationServerErrorBackoff.recordVerdict(on: clientEventID)
      await liveSession.forgetEarlierOffers(of: clientEventID)
      await resolveParkedRefusalsIfNeeded()
      // #1130: the write this answers was claimed and sent by its own pass. Another pass is needed only when a write
      // waits to be claimed (a claim with no room in flight, or a probe after a transient error, left some) or a failed
      // write waits to be retried; asking every time doubled the claims. Upstream `Reactor.js` settles the mutation
      // on `transact-ok` and flushes nothing.
      if await automaticDeliveryWorkWaits() {
        await startLiveMutationDeliveryIfNeeded()
      }

    case let .streamAppend(append):
      guard let delivery = await liveSession.takeDeliveredStreamAppend(
        clientEventID: append.clientEventID
      ) else {
        return
      }
      let seenOffset: Int64
      do {
        seenOffset = try await applyLiveStreamAppend(delivery)
      } catch let error as InstantError where error.operation == "fetch Instant stream file" {
        switch await liveSession.recordStreamFileFetchFailure(
          clientEventID: delivery.clientEventID
        ) {
        case let .failure(failure):
          throw failure
        case .requestReconnect, .deliver, .ignored:
          throw error
        }
      }
      await liveSession.recordDeliveredStreamAppend(delivery, seenOffset: seenOffset)
      if delivery.done {
        await retireFinishedStreamReader(delivery)
      }

    case let .error(error):
      // #2037: a rate limit is the app's state, not one operation's: the status says so until the server answers again.
      if InstantConnectionFailure.isRateLimit(status: error.status, type: error.type) {
        recordRateLimit(error)
      }
      // Query and stream errors carry client event IDs too, but they are not
      // mutation delivery responses and therefore have no SQLite claim token.
      // Route those feature-owned errors before interpreting a missing token as
      // a stale mutation response.
      if let refusedReaderKey = await liveSession.retireRejectedStreamReader(
        clientEventID: error.clientEventID?.nilIfEmpty,
        message: error.message
      ) {
        await endStreamContentObservations(ofRefusedReader: refusedReaderKey, error: error)
        return
      }
      // Upstream `Stream.ts` `onRecieveError` routes stream errors by the original event: an `append-stream` error
      // goes to the writer's `onAppendFailed`, and a `start-stream` error to the pending start, which
      // `InstantRuntimeLiveSession.record` already ended with it for the writer's catch-up to record (ADR 0017).
      switch error.originalEvent?.op {
      case "append-stream"?:
        if let serverStreamID = error.originalEvent?.fields["stream-id"]?.stringValue,
          await restartStreamWriterAfterFailedAppend(serverStreamID: serverStreamID, reason: error.message)
        {
          return
        }
      case "start-stream"?:
        InstantDiagnostics.shared.record(
          .warning,
          subsystem: "instant-swift-data-core",
          category: "stream",
          event: "stream.start-error",
          message: "Instant refused to start a stream; the stream's writer records the refusal and the socket stays open.",
          metadata: [
            "clientEventID": error.clientEventID ?? "",
            "clientID": error.originalEvent?.fields["client-id"]?.stringValue ?? "",
            "errorMessage": error.message,
            "serverStatus": error.status.map(String.init) ?? "",
            "serverType": error.type ?? "",
          ],
          correlationID: error.clientEventID
        )
        return
      default:
        break
      }
      if let originalEvent = error.originalEvent,
        originalEvent.op == "add-query",
        let query = originalEvent.fields["q"]
      {
        let registrationKey = try InstantLiveQueryEncoder.registrationKey(for: query)
        // Upstream `Reactor.js` `_handleReceiveError` only notifies the query's error callbacks; the subscription
        // stays in `queryCbs`, and `_flushPendingMessages` sends add-query again for every subscription on the next
        // `init-ok`. Swift retires a query only when the server would refuse it again (a permission or validation
        // rejection), so a reconnect does not re-send a query that cannot succeed. A stalled server answers with
        // 500 `operation-timed-out`; retiring the query then froze its view until relaunch (#324).
        let rejectionRepeats = Self.addQueryRejectionRepeats(error)
        let rejection = InstantError(
          code: Self.isPermissionError(error)
            ? .permissionRejected
            : rejectionRepeats ? .validationFailed : .networkFailed,
          operation: "run Instant live query",
          serverEventID: originalEvent.clientEventID ?? error.clientEventID,
          serverStatus: error.status,
          serverType: error.type,
          serverHint: error.hint,
          serverTraceID: error.traceID,
          serverOriginalEventTraceID: error.originalEventTraceID,
          message: error.message,
          recovery: rejectionRepeats
            ? "Inspect the rejected query and its Instant permissions without reconnecting the healthy live session."
            : "The query stays registered and is sent again on this socket after a backoff."
        )
        if rejectionRepeats, await liveSession.retireRejectedQuery(key: registrationKey) {
          await liveQueryResultState.unload(key: registrationKey)
        }
        await liveQueryAcknowledgements.reject(key: registrationKey, error: rejection)
        recordActorHop(.liveSession)
        await liveSession.recordQueryFailed(key: registrationKey)
        // Upstream `notifyQueryError`: the query's observers see the error and keep their streams (#360).
        await liveQueryErrors.publish(rejection, for: registrationKey)
        // A healthy socket never reconnects, so a query that waited for the next `init-ok` waited forever (#360):
        // send it again on this socket once the backoff of its consecutive failures has passed.
        let retry: (attempt: Int, delayMilliseconds: UInt64)?
        if rejectionRepeats {
          retry = nil
        } else {
          let policy = configuration.liveServerErrorRetryPolicy
          let retryFloor = Self.serverRetryFloorMilliseconds(error, now: configuration.now().milliseconds)
          recordActorHop(.liveSession)
          retry = await liveSession.scheduleQueryResend(
            key: registrationKey,
            delayMilliseconds: { max(policy.delayMilliseconds(afterFailure: $0), retryFloor) },
            sleep: configuration.liveQueryRetrySleep
          )
        }
        InstantDiagnostics.shared.record(
          error: rejection,
          subsystem: "instant-swift-data-core",
          category: "query",
          event: rejectionRepeats ? "query.live-rejected" : "query.live-failed",
          message: rejectionRepeats
            ? "Instant rejected one live query without interrupting the shared socket."
            : "One Instant live query failed on the server; it stays registered and is sent again on this socket after a backoff.",
          metadata: [
            "registrationKey": registrationKey,
            "retired": String(rejectionRepeats),
            "attempt": retry.map { String($0.attempt) } ?? "",
            "retryDelayMilliseconds": retry.map { String($0.delayMilliseconds) } ?? "",
          ]
        )
        if let retry {
          await configuration.onServerErrorRetryScheduledForTesting?(
            .query(registrationKey),
            retry.attempt,
            retry.delayMilliseconds
          )
        }
        return
      }
      let clientEventID = error.clientEventID?.nilIfEmpty
      let mutationDisposition: InstantLiveMutationErrorDisposition
      if let clientEventID {
        recordActorHop(.persistence)
        mutationDisposition = try await persistence.liveMutationErrorDisposition(
          id: clientEventID,
          claimantID: automaticDeliveryClaimantID,
          claimToken: mutationClaimToken
        )
      } else {
        mutationDisposition = .missing
      }
      if case .alreadyTerminal = mutationDisposition {
        InstantDiagnostics.shared.record(
          .debug,
          subsystem: "instant-swift-data-core",
          category: "outbox",
          event: "outbox.mutation.server-error-already-recorded",
          message: "Ignored a duplicate terminal mutation error already recorded in SQLite.",
          metadata: [
            "mutationID": clientEventID ?? "",
            "errorMessage": error.message,
          ],
          correlationID: clientEventID
        )
        return
      }
      if case .stale = mutationDisposition {
        InstantDiagnostics.shared.record(
          .debug,
          subsystem: "instant-swift-data-core",
          category: "outbox",
          event: "outbox.mutation.server-error-stale-claim",
          message: "Ignored a mutation error after this socket lost its durable delivery claim.",
          metadata: [
            "mutationID": clientEventID ?? "",
            "errorMessage": error.message,
          ],
          correlationID: clientEventID
        )
        return
      }
      if let clientEventID,
        case let .owned(claimToken) = mutationDisposition
      {
        if Self.isRetryableMutationError(error) {
          try await retryMutationAfterTransientServerError(
            id: clientEventID,
            claimToken: claimToken,
            error: error
          )
          return
        }
        if Self.isPermissionError(error),
          try await resolveRefusedWriteIfCovered(id: clientEventID, claimToken: claimToken, error: error)
        {
          return
        }
        // A refusal of a re-sent write that an earlier connection offered without an answer is a replay: the earlier
        // offer may have been applied, with a newer write of the same row after it (Recording 023, #296).
        recordActorHop(.liveSession)
        let isReplay = await liveSession.mayHaveAppliedAnEarlierOffer(of: clientEventID)
        let refusalKind = isReplay ? "replay" : "first-offer"
        InstantDiagnostics.shared.record(
          .error,
          subsystem: "instant-swift-data-core",
          category: "outbox",
          event: "outbox.mutation.server-error-terminal",
          message: isReplay
            ? "Server refused a re-sent outbox mutation that an earlier connection offered without an answer; a newer write of the same row may already be applied."
            : "Server permanently rejected an outbox mutation.",
          metadata: [
            "mutationID": clientEventID,
            "errorMessage": error.message,
            "serverStatus": error.status.map(String.init) ?? "",
            "serverType": error.type ?? "",
            "serverTraceID": error.traceID ?? "",
            "serverHint": error.hint?.compactJSONText ?? "",
            "refusalKind": refusalKind,
          ].merging(InstantMutationRefusal(hint: error.hint, transaction: nil).metadata) { current, _ in current },
          correlationID: clientEventID
        )
        await recordRefusedWrite(mutationID: clientEventID, error: error, refusalKind: refusalKind)
        _ = try await failClaimedMutation(
          id: clientEventID,
          failure: Self.mutationFailure(from: error),
          requiredClaimToken: claimToken,
          recordsConnectionFailure: false
        )
        await mutationServerErrorBackoff.forget(clientEventID)
        await liveSession.forgetEarlierOffers(of: clientEventID)
        await resolveParkedRefusalsIfNeeded()
        await startLiveMutationDeliveryIfNeeded()
        return
      }
      // No write, query, or stream owns this error: an answer to a write this runtime no longer holds, a refusal
      // for a stream reader whose observation already ended, or a server error without a request. Upstream
      // `Reactor.js` `_handleReceiveError` logs such an error (`console.error`) and keeps the socket; closing a
      // healthy socket for it would only re-add every query. Swift used to throw here, which reconnected.
      InstantDiagnostics.shared.record(
        .error,
        subsystem: "instant-swift-data-core",
        category: "transport",
        event: "websocket.error-unrouted",
        message: "Instant sent an error that no write, query, or stream owns; the socket stays open.",
        metadata: [
          "clientEventID": error.clientEventID ?? "",
          "originalEventOp": error.originalEvent?.op ?? "",
          "errorMessage": error.message,
          "serverStatus": error.status.map(String.init) ?? "",
          "serverType": error.type ?? "",
          "serverTraceID": error.traceID ?? "",
        ],
        correlationID: error.clientEventID
      )

    case let .appendFailed(failed):
      _ = await restartStreamWriterAfterFailedAppend(
        serverStreamID: failed.streamID,
        reason: "Instant could not flush the stream's appends (append-failed)."
      )

    case .initOK, .joinRoomOK, .leaveRoomOK, .startStreamOK,
      .streamFlushed, .other:
      break

    case .refreshPresence, .patchPresence, .serverBroadcast:
      // Room frames never reach the applier: the live session hands them to `handleLiveRoomEvent` (#461).
      break
    }
  }

  /// Applies a room frame beside the query applier, in arrival order (#461). A frame that cannot be applied is logged
  /// and dropped; the next refresh-presence restates the room.
  private func handleLiveRoomEvent(
    _ event: InstantLiveServerEvent,
    room: InstantRoomHandle,
    sessionID: String?
  ) async {
    do {
      switch event {
      case let .refreshPresence(refresh):
        await applyLivePresenceRefresh(refresh, in: room, sessionID: sessionID)
      case let .patchPresence(patch):
        try await applyLivePresencePatch(patch, in: room, sessionID: sessionID)
      case let .serverBroadcast(broadcast):
        try await applyLiveServerBroadcast(broadcast, in: room)
      default:
        break
      }
    } catch {
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "presence",
        event: "live-room.frame-failed",
        message: "Dropped a room frame the runtime could not apply.",
        metadata: ["op": event.op, "roomType": room.type]
      )
    }
  }

  /// The server refused or could not flush an append of a stream this device writes (`append-failed`, or an `error`
  /// for `append-stream`). Upstream `Stream.ts` `onAppendFailed` restarts that write stream on the same socket
  /// (`onDisconnect`, then `onConnectionReconnect`). Swift takes the writer off the live path and runs its catch-up,
  /// which restarts it with its stored reconnect token and resends from SQLite what the server lacks; the socket and
  /// every query on it stay as they are (library-78).
  ///
  /// Returns whether a writer this device holds owns the stream.
  private func restartStreamWriterAfterFailedAppend(serverStreamID: String, reason: String) async -> Bool {
    recordActorHop(.liveSession)
    guard await liveSession.markStreamWriterBehind(serverStreamID: serverStreamID, reason: reason) else {
      return false
    }
    InstantDiagnostics.shared.record(
      .warning,
      subsystem: "instant-swift-data-core",
      category: "stream",
      event: "stream.writer-append-failed",
      message:
        "Instant did not take an append of a stream this device writes; the writer restarts on this connection and resends from the server's offset.",
      metadata: [
        "serverStreamID": serverStreamID,
        "errorMessage": reason,
      ]
    )
    startStreamWriterCatchUp()
    return true
  }

  /// The server answered the live query `key`: its error clears for its observers and its backoff starts over
  /// (#360).
  private func recordLiveQueryAnswered(key: String) async {
    recordActorHop(.liveSession)
    await liveSession.recordQueryAnswered(key: key)
    await liveQueryErrors.publish(nil, for: key)
  }

  private static func isRetryableMutationError(_ error: InstantLiveErrorMessage) -> Bool {
    let type = error.type?.lowercased() ?? ""
    // #2037: upstream answers a rate-limited operation over the socket with status 400 and type `rate-limited`; the
    // write can succeed later, so it stays queued and is offered again after the server's retry time.
    if InstantConnectionFailure.isRateLimit(status: error.status, type: error.type) {
      return true
    }
    if isPermissionError(error) {
      return false
    }
    if let status = error.status,
      status == 408 || status == 425 || status == 429 || (500...599).contains(status)
    {
      return true
    }
    if type.contains("timeout")
      || type.contains("network")
      || type.contains("service-unavailable")
      || type.contains("temporarily-unavailable")
    {
      return true
    }
    return isRetryableMutationFailureMessage(error.message)
  }

  /// Whether the server would refuse this add-query again (#324): a permission or validation rejection, or another
  /// 4xx except a request timeout or a rate limit. Server failures (5xx), timeouts, and errors without a status are
  /// transient, as upstream treats every add-query error.
  private static func addQueryRejectionRepeats(_ error: InstantLiveErrorMessage) -> Bool {
    let type = error.type?.lowercased() ?? ""
    // #2037: a rate limit (status 400 over the socket) ends; the query is sent again after the server's retry time.
    if InstantConnectionFailure.isRateLimit(status: error.status, type: error.type) {
      return false
    }
    if type.contains("timed-out") || type.contains("timeout") {
      return false
    }
    if let status = error.status {
      if (500...599).contains(status) || status == 408 || status == 429 {
        return false
      }
      if (400...499).contains(status) {
        return true
      }
    }
    return isPermissionError(error)
      || type.contains("validation")
      || type.contains("invalid")
  }

  private static func isPermissionError(_ error: InstantLiveErrorMessage) -> Bool {
    let type = error.type?.lowercased() ?? ""
    let message = error.message.lowercased()
    if error.status == 401 || error.status == 403 {
      return true
    }
    if let status = error.status, (500...599).contains(status) {
      return false
    }
    if type.contains("permission")
      || type.contains("unauthorized")
      || type.contains("forbidden")
    {
      return true
    }
    return message.contains("permission denied")
      || message.contains("not permitted")
      || message.contains("unauthorized")
      || message.contains("forbidden")
  }

  private static func isRetryableMutationFailureMessage(_ rawMessage: String) -> Bool {
    InstantAutomaticFailedMutationRetryPolicy
      .isIndependentlyRetryableFailureMessage(rawMessage)
  }

  private static func mutationFailure(
    from error: InstantLiveErrorMessage
  ) -> InstantMutationFailure {
    let code: InstantError.Code =
      if isPermissionError(error) {
        .permissionRejected
      } else {
        .validationFailed
      }
    return InstantMutationFailure(
      code: code,
      message: error.message,
      status: error.status,
      type: error.type,
      hint: error.hint,
      traceID: error.traceID,
      originalEventTraceID: error.originalEventTraceID
    )
  }

  /// Retries at most one bounded failed-mutation window, then releases the
  /// operation gate so delivery and local writes can make progress.
  ///
  /// `nil` means the exact row proof lost a race and the pump should reload a
  /// fresh window after yielding. A non-nil result says whether another
  /// eligible window remains.
  private func retryOnePersistedTransientMutationFailureWindow() async throws -> Bool? {
    try await enterOperationGateUnlessCancelled(
      operation: "retry one persisted transient mutation failure window",
      priority: .background,
      writes: []
    )
    do {
      let reservedMutationIDs = await automaticMutationRetryReservations.snapshot()
      recordActorHop(.persistence)
      guard let application = try await persistence.retryAutomaticFailedMutationWindow(
        after: nil,
        excludingMutationIDs: reservedMutationIDs
      ) else {
        await leaveOperationGate()
        return nil
      }

      recordActorHop(.outbox)
      for mutation in application.retriedMutations {
        await outbox.replaceIfPresent(mutation)
      }
      for mutation in application.isolatedMutations {
        await outbox.replaceIfPresent(mutation)
      }
      for mutation in application.quarantinedMutations {
        await outbox.replaceIfPresent(mutation)
      }
      _ = try? await publishConnectionStatusWithGateHeld()
      await leaveOperationGate()
      return application.hasMoreCandidates
    } catch {
      await leaveOperationGate()
      throw error
    }
  }

  private func applyLiveStreamAppend(_ append: InstantLiveStreamAppend) async throws -> Int64 {
    // Only the stored byte count matters here, not the content: reading the whole stream for every append made each
    // append cost the stream's length.
    var storedByteCount = try await persistence.loadStreamContentByteCount(
      appID: configuration.appID,
      streamID: append.streamID
    )
    if storedByteCount == nil {
      let userID = try await resolvedAuthenticatedUserID(
        operation: "bootstrap stream metadata",
        noun: "Stream"
      )
      _ = try await persistence.ensureStreamMetadata(
        appID: configuration.appID,
        streamID: append.streamID,
        clientID: append.clientID?.nilIfEmpty ?? append.streamID,
        userID: userID,
        createdAt: configuration.now()
      )
      storedByteCount = try await persistence.loadStreamContentByteCount(
        appID: configuration.appID,
        streamID: append.streamID
      )
    }
    guard let seenOffset = storedByteCount else {
      throw InstantError(
        code: .persistenceFailed,
        operation: "bootstrap stream metadata",
        serverEventID: append.clientEventID,
        message: "Instant stream '\(append.streamID)' was not readable after metadata bootstrap.",
        recovery: "Inspect the local stream persistence transaction and retry the subscription."
      )
    }
    let materialization = try await InstantStreamFileAppendMaterializer.materialize(
      append,
      seenOffset: seenOffset,
      transport: streamFileTransport
    )

    if !materialization.data.isEmpty {
      guard let content = String(data: materialization.data, encoding: .utf8) else {
        throw InstantError(
          code: .decodeFailed,
          operation: "materialize Instant stream append",
          path: "content",
          serverEventID: append.clientEventID,
          message: "Instant stream file content is not valid UTF-8.",
          recovery: "Reconnect from a server-confirmed UTF-8 byte boundary."
        )
      }
      _ = try await appendStreamContent(
        streamID: append.streamID,
        content: content,
        expectedOffset: seenOffset
      )
    }
    if append.done {
      _ = try await closeStream(
        streamID: append.streamID,
        abortReason: append.abortReason
      )
    }
    return materialization.nextSeenOffset
  }

  /// A `refresh-presence` replaces the room's peers in memory, in one turn and without SQLite or the operation gate,
  /// as `Reactor.js` `_setPresencePeers` does (#461).
  private func applyLivePresenceRefresh(
    _ refresh: InstantLivePresenceRefresh,
    in room: InstantRoomHandle,
    sessionID: String?
  ) async {
    let summary = await roomPresenceState.replacePeers(
      in: room,
      sessions: refresh.sessions,
      excludingSessionID: sessionID,
      appID: configuration.appID,
      receivedAt: configuration.now()
    )
    InstantDiagnostics.shared.record(
      .trace,
      subsystem: "instant-swift-data-core",
      category: "presence",
      event: "live-presence.refresh-applied",
      message: "Applied a live room presence refresh.",
      metadata: [
        "roomType": room.type,
        "sessionCount": String(refresh.sessions.count),
        "remoteMemberCount": String(summary.peerCount),
        "localMemberCount": String(summary.localCount),
        "observerCount": String(summary.observerCount),
      ]
    )
  }

  /// A `patch-presence` edits the room's peers in memory, in one turn and without SQLite or the operation gate, as
  /// `Reactor.js` `_patchPresencePeers` does (#461).
  private func applyLivePresencePatch(
    _ patch: InstantLivePresencePatch,
    in room: InstantRoomHandle,
    sessionID: String?
  ) async throws {
    let summary = try await roomPresenceState.patchPeers(
      in: room,
      edits: patch.edits,
      excludingSessionID: sessionID,
      appID: configuration.appID,
      receivedAt: configuration.now()
    )
    InstantDiagnostics.shared.record(
      .trace,
      subsystem: "instant-swift-data-core",
      category: "presence",
      event: "live-presence.patch-applied",
      message: "Applied a live room presence patch.",
      metadata: [
        "roomType": room.type,
        "editCount": String(patch.edits.count),
        "remoteMemberCount": String(summary.peerCount),
        "localMemberCount": String(summary.localCount),
        "observerCount": String(summary.observerCount),
      ]
    )
  }

  private func applyLiveServerBroadcast(
    _ broadcast: InstantLiveServerBroadcast,
    in room: InstantRoomHandle
  ) async throws {
    guard !broadcast.topic.isEmpty,
      case let .object(envelope)? = broadcast.envelope,
      let rawPayload = envelope["data"]
    else {
      throw InstantError(
        code: .decodeFailed,
        operation: "apply Instant live server broadcast",
        message: "server-broadcast must include room-id, topic, and data.data.",
        recovery: "Inspect the canonical Instant server-broadcast payload."
      )
    }
    let peerID: String
    if case let .string(value)? = envelope["peer-id"] {
      peerID = value
    } else {
      peerID = "unknown-peer"
    }
    let userID: String
    if case let .object(user)? = envelope["user"],
      case let .string(value)? = user["id"]
    {
      userID = value
    } else {
      userID = peerID
    }
    // Recorded once, in memory: every event observer receives it, and snapshot observers see the topic's recent
    // messages, as `Reactor.js` hands each broadcast to the subscribers without storing it (#461).
    await roomTopicsState.record(
      InstantRoomTopicMessage(
        id: broadcast.clientEventID?.nilIfEmpty ?? configuration.makeID(),
        appID: configuration.appID,
        room: room,
        topic: broadcast.topic,
        userID: userID,
        peerID: peerID,
        payload: rawPayload.jsonValue,
        createdAt: configuration.now()
      )
    )
  }

  @discardableResult
  @concurrent
  package func sendOutstandingMutationsToLiveSession() async -> Bool {
    guard configuration.liveTransport != nil else { return true }
    let outstanding: InstantAutomaticOutboxTransportSelection
    do {
      outstanding = try await automaticOutboxTransportMutationsForDelivery()
    } catch {
      recordOutboxTransportHydrationFailure(error)
      if Self.requiresManualOptimisticEffectRecovery(error) {
        await suspendDeliveryForManualOptimisticEffectRecovery(error)
      }
      return false
    }
    do {
      let shouldContinueImmediately = try await deliverAutomaticOutboxSelection(outstanding)
      if shouldContinueImmediately {
        await startLiveMutationDeliveryIfNeeded()
      }
      return true
    } catch {
      if Self.callerOwnsLiveSessionFailure(error), await liveSession.isOpen {
        await scheduleReconnect(
          after: error,
          event: "connection.mutation-delivery-failed",
          message: "Instant could not send durable mutations and will reconnect before retrying.",
          replacesOpenSession: true
        )
      }
      return true
    }
  }

  /// Whether a delivery pass would find work (#1130): a row to claim, or a failed write to retry. Read without the
  /// operation gate, in one persistence turn; a write that lands after it asks for its own pass, and a read that fails
  /// asks for a pass, as before.
  private func automaticDeliveryWorkWaits() async -> Bool {
    let reservedMutationIDs = await automaticMutationRetryReservations.snapshot()
    do {
      return try await withPersistence { persistence in
        try persistence.hasAutomaticDeliveryCandidate()
          || persistence.hasAutomaticFailedMutationRetryCandidate(excludingMutationIDs: reservedMutationIDs)
      }
    } catch {
      return true
    }
  }

  /// Runs one fair pump turn: one bounded retry transition followed by one
  /// bounded delivery claim/send. Returning continuation to the coalescing
  /// pump yields between turns instead of holding the operation gate across a
  /// queue-depth-dependent sweep.
  private func runAutomaticMutationPumpPass()
    async -> InstantRuntimeMutationDeliveryPumpPassResult
  {
    var retryNeedsContinuation = false
    var retryNeedsBackoff = false
    do {
      try Task.checkCancellation()
      // #1130: the retry window takes the operation gate at background priority, and every pass took it, so a write's
      // delivery queued behind it though nothing had failed (176 turns for 88 writes in #1074's recording exercise).
      // The read the connection's opening makes says whether a failure waits; one that lands after it waits for the
      // next pass, as one that landed just after the gated window did. (A transient server error does not land here:
      // it releases its claim and schedules the pass that sends it again.)
      let reservedMutationIDs = await automaticMutationRetryReservations.snapshot()
      recordActorHop(.persistence)
      if try await persistence.hasAutomaticFailedMutationRetryCandidate(excludingMutationIDs: reservedMutationIDs) {
        if let hasMoreCandidates = try await retryOnePersistedTransientMutationFailureWindow() {
          retryNeedsContinuation = hasMoreCandidates
        } else {
          retryNeedsBackoff = true
        }
      }
    } catch is CancellationError {
      return .finished
    } catch {
      if Self.requiresManualOptimisticEffectRecovery(error) {
        await suspendDeliveryForManualOptimisticEffectRecovery(error)
        return .finished
      }
      recordFailedMutationRetryWindowFailure(error)
      retryNeedsBackoff = true
    }

    await configuration.onAutomaticMutationPumpRetryWindowCompletedForTesting?()

    // A write the server answered with a transient error pauses delivery for its backoff (#376); the wake set when
    // it failed runs this pass again when the pause ends.
    if let resumesAt = await mutationServerErrorBackoff.pauseDeadline(now: configuration.now().milliseconds) {
      await scheduleLiveMutationDeadlineWake(at: resumesAt)
      return retryNeedsBackoff ? .retryAfterFailure : .finished
    }

    let outstanding: InstantAutomaticOutboxTransportSelection
    do {
      try Task.checkCancellation()
      // Claiming reclaims expired claims as acknowledgement timeouts: keep them while a frame is still applying (#296),
      // and keep the late ones while the session still delivers frames (#1942).
      recordActorHop(.liveSession)
      let reading = await liveSession.acknowledgementReading()
      try await deferAcknowledgementDeadlinesWhileAFrameIsApplied(reading.frameBeingApplied)
      outstanding = try await automaticOutboxTransportMutationsForDelivery(
        probesOneWrite: await mutationServerErrorBackoff.probesOneWrite,
        keepsLateClaims: await lateClaimKeep(reading.takenFrames)
      )
    } catch is CancellationError {
      return .finished
    } catch {
      if Self.requiresManualOptimisticEffectRecovery(error) {
        await suspendDeliveryForManualOptimisticEffectRecovery(error)
        return .finished
      }
      recordOutboxTransportHydrationFailure(error)
      return .retryAfterFailure
    }
    do {
      try Task.checkCancellation()
      // #653: windows claimed at save before this pass's claim, in save order, then its own. One claimed for a session
      // that has ended since is not sent; this pass claimed its writes again, behind the writes before them.
      for earlier in outstanding.claimedAtSaveBefore {
        do {
          _ = try await deliverAutomaticOutboxSelection(earlier)
        } catch is InstantClaimedForEndedLiveSession {
          continue
        }
      }
      let deliveryNeedsContinuation = try await deliverAutomaticOutboxSelection(outstanding)
      if retryNeedsBackoff {
        return .retryAfterFailure
      }
      return retryNeedsContinuation || deliveryNeedsContinuation
        ? .continueImmediately
        : .finished
    } catch is CancellationError {
      return .finished
    } catch {
      // A receive-loop failure may close the session between SQLite claim
      // admission and this send. That failure already owns the reconnect;
      // scheduling a second one makes the controller reopen a healthy
      // replacement session again and can strand the retry indefinitely.
      if Self.callerOwnsLiveSessionFailure(error), await liveSession.isOpen {
        await scheduleReconnect(
          after: error,
          event: "connection.mutation-delivery-failed",
          message: "Instant could not send durable mutations and will reconnect before retrying.",
          replacesOpenSession: true
        )
      }
      return .finished
    }
  }

  /// Keeps this socket's delivery claims while its receive loop is still applying a server frame (#296).
  ///
  /// The durable acknowledgement deadline exists to notice a silent server. A frame that is still being applied proves
  /// the server answered, and the answer to the outbox head may be queued behind it on the same socket. Treating the
  /// head as unacknowledged then replaces the connection, drops that answer, cancels the frame's work, and repeats the
  /// same work on the next connection. In Recording 023 (build 69) the first query result after each connection
  /// started a 22-25 s rebase of a 2,487-mutation outbox, so the 6 s deadline replaced the connection 385 times in
  /// 84 minutes and the outbox never drained.
  ///
  /// Upstream `Reactor.js` handles each frame synchronously (`_handleReceive`), so its mutation timers cannot fire
  /// while a frame is handled. This moves the claims' deadlines instead of reclaiming them, which keeps that outcome
  /// under Swift's durable claims. A frame applied for longer than `acknowledgementDeferralLimitMilliseconds` is
  /// treated as stuck: the deadline expires as before, and that is reported as a warning.
  /// #1383: a server apply did one more piece of work.
  private func noteServerApplyProgress() {
    serverApplyProgress.withLock { $0 &+= 1 }
  }

  /// #1383: the progress a server apply reports between its steps, for a test frame that stands in for a long apply.
  package func noteServerApplyProgressForTesting() {
    noteServerApplyProgress()
  }

  private func deferAcknowledgementDeadlinesWhileAFrameIsApplied(
    _ frameBeingApplied: (sequence: UInt64, op: String)?
  ) async throws {
    let limit = configuration.acknowledgementDeferralLimitMilliseconds
    guard limit > 0, let frame = frameBeingApplied else {
      await acknowledgementDeferral.reset()
      return
    }
    let now = configuration.now()
    // #1383: timed from the frame's last progress, so the limit catches a frame that stopped, not one still working.
    let progress = serverApplyProgress.withLock { $0 }
    let behindFrameMilliseconds = await acknowledgementDeferral.milliseconds(
      behindFrame: frame.sequence,
      progress: progress,
      now: now
    )
    guard behindFrameMilliseconds < limit else {
      InstantDiagnostics.shared.record(
        .warning,
        subsystem: "instant-swift-data-core",
        category: "outbox",
        event: "outbox.mutation.ack-deadline-deferral-exhausted",
        message:
          "A server frame has made no progress for longer than the acknowledgement deferral limit; unacknowledged claims now expire as timeouts.",
        metadata: [
          "frameOp": frame.op,
          // Since the frame was first seen, or since server applies last reported progress (#1383).
          "applyingForMilliseconds": String(behindFrameMilliseconds),
          "limitMilliseconds": String(limit),
          "serverApplyProgress": String(progress),
        ]
      )
      return
    }
    recordActorHop(.persistence)
    let deferral = try await persistence.deferAutomaticOutboxClaimDeadlines(
      claimantID: automaticDeliveryClaimantID,
      earliestDeadlineMilliseconds: InstantMutationAcknowledgementDeadlinePolicy.deadlineMilliseconds(
        after: now,
        inFlightOrdinal: 1
      )
    )
    guard deferral.deferredClaimCount > 0 else { return }
    InstantDiagnostics.shared.record(
      .info,
      subsystem: "instant-swift-data-core",
      category: "outbox",
      event: "outbox.mutation.ack-deadline-deferred",
      message:
        "Kept this socket's delivery claims: its receive loop is still applying a server frame, and the next acknowledgement may be queued behind it.",
      metadata: [
        "frameOp": frame.op,
        "applyingForMilliseconds": String(behindFrameMilliseconds),
        "deferredClaimCount": String(deferral.deferredClaimCount),
        "nextClaimDeadlineMilliseconds": deferral.nextClaimDeadlineMilliseconds.map(String.init) ?? "",
      ]
    )
  }

  /// Whether this pass's claim keeps the claims that passed their acknowledgement deadline, instead of reclaiming them as
  /// timeouts, which replaces the session (#1942).
  ///
  /// The deadline exists to notice a session that went quiet, such as a half-open socket, not a slow one. On a busy Mac
  /// one write's answer came 6.3 s after it was sent while its session kept delivering frames; the expiry of its claim
  /// replaced the session 16 times in 13 minutes, every one-shot read in flight failed each time, and the next session
  /// accepted the same write 1.6 s later. Upstream `Reactor.js` fails only that transaction when its timer fires
  /// (`_sendMutation`) and keeps the socket; Swift keeps the write, so it keeps the claim, while the session's applier
  /// took a frame within one acknowledgement interval. A write kept for `acknowledgementDeferralLimitMilliseconds`
  /// (120 s) is given up as before, so a lost answer cannot hold the queue forever.
  private func lateClaimKeep(
    _ takenFrames: (generation: Int, count: UInt64)?
  ) async -> (keep: InstantLateClaimKeep, quietMilliseconds: Int64)? {
    let limit = configuration.acknowledgementDeferralLimitMilliseconds
    guard limit > 0, let takenFrames else { return nil }
    let decision = await acknowledgementDeferral.lateClaimKeep(
      generation: takenFrames.generation,
      takenFrames: takenFrames.count,
      now: configuration.now(),
      interval: InstantMutationAcknowledgementDeadlinePolicy.baseIntervalMilliseconds,
      limit: limit
    )
    return decision.keep.map { ($0, decision.quietMilliseconds) }
  }

  /// Records and reports the claims an admission kept past their deadline, or the late writes it gave up on (#1942).
  private func noteLateClaims(
    _ window: InstantAutomaticOutboxClaimWindow,
    keep: (keep: InstantLateClaimKeep, quietMilliseconds: Int64),
    now: InstantTimestamp
  ) async {
    let limit = configuration.acknowledgementDeferralLimitMilliseconds
    let keptForMilliseconds = await acknowledgementDeferral.noteLateClaims(
      kept: window.keptLateMutationIDs,
      givenUp: window.givenUpLateMutationIDs,
      now: now,
      limit: limit
    )
    if !window.givenUpLateMutationIDs.isEmpty {
      InstantDiagnostics.shared.record(
        .warning,
        subsystem: "instant-swift-data-core",
        category: "outbox",
        event: "outbox.mutation.ack-late-wait-exhausted",
        message:
          "A write stayed unanswered past its acknowledgement deadline for the deferral limit on a session that still delivers frames; its claim expires as a timeout and the session is replaced.",
        metadata: [
          "givenUpCount": String(window.givenUpLateMutationIDs.count),
          "givenUpMutationIDs": window.givenUpLateMutationIDs.prefix(12).joined(separator: ","),
          "limitMilliseconds": String(limit),
          "quietMilliseconds": String(keep.quietMilliseconds),
        ]
      )
    } else if let first = window.keptLateMutationIDs.first {
      InstantDiagnostics.shared.record(
        .notice,
        subsystem: "instant-swift-data-core",
        category: "outbox",
        event: "outbox.mutation.ack-late-kept",
        message:
          "Kept delivery claims past their acknowledgement deadline: the session still delivers frames, so the answers are late, not lost.",
        metadata: [
          "keptCount": String(window.keptLateMutationIDs.count),
          "firstMutationID": first,
          "keptForMilliseconds": String(keptForMilliseconds),
          "quietMilliseconds": String(keep.quietMilliseconds),
          "limitMilliseconds": String(limit),
          "nextClaimDeadlineMilliseconds": window.nextClaimDeadlineMilliseconds.map(String.init) ?? "",
        ],
        correlationID: first
      )
    }
  }

  /// Frees the claim of a window a write's save claimed for a session that has ended (#653), under the operation gate,
  /// as a disconnect frees every claim; one that is gone already is left as it is. A claim it cannot free expires at its
  /// deadline, and the next pass claims its writes again.
  private func releaseAutomaticOutboxClaimForEndedSession(
    _ selection: InstantAutomaticOutboxTransportSelection
  ) async {
    guard let claimToken = selection.claimToken else { return }
    do {
      try await enterOperationGateUnlessCancelled(operation: "release a claim made for an ended session")
    } catch {
      return
    }
    do {
      recordActorHop(.persistence)
      let released = try await persistence.releaseAutomaticOutboxClaim(token: claimToken)
      recordActorHop(.outbox)
      for mutationID in released {
        await outbox.remove(id: mutationID)
      }
    } catch {
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "outbox",
        event: "outbox.mutation.ended-session-claim-release-failed",
        message: "Instant could not release a claim made for a session that has ended; it expires at its deadline.",
        metadata: ["claimedMutationCount": String(selection.claimedMutationIDs.count)]
      )
    }
    await leaveOperationGate()
  }

  /// Sends a window a write's own save claimed (#653), as a pass sends the window it claims.
  private func deliverClaimedAtSave(
    _ selection: InstantAutomaticOutboxTransportSelection
  ) async -> InstantRuntimeMutationDeliveryPumpPassResult {
    await configuration.onClaimedAtSaveDeliveryStartingForTesting?(selection.mutations.map(\.mutationID))
    do {
      try Task.checkCancellation()
      return try await deliverAutomaticOutboxSelection(selection) ? .continueImmediately : .finished
    } catch is CancellationError {
      return .finished
    } catch is InstantClaimedForEndedLiveSession {
      // Its session ended after the save claimed it, and a newer one is open: a pass claims its writes again from the
      // head of the outbox, behind the writes the disconnect put back.
      return .continueImmediately
    } catch {
      // As a pass's send: the claims were released for the next pass; a receive-loop failure owns the reconnect.
      if Self.callerOwnsLiveSessionFailure(error), await liveSession.isOpen {
        await scheduleReconnect(
          after: error,
          event: "connection.mutation-delivery-failed",
          message: "Instant could not send durable mutations and will reconnect before retrying.",
          replacesOpenSession: true
        )
      }
      return .finished
    }
  }

  private func deliverAutomaticOutboxSelection(
    _ selection: InstantAutomaticOutboxTransportSelection
  ) async throws -> Bool {
    try Task.checkCancellation()
    var encodingAttributeRevision: Int64?
    if !selection.mutations.isEmpty {
      recordActorHop(.persistence)
      encodingAttributeRevision = try await persistence.currentAttributeRevision()
    }
    recordActorHop(.liveSession)
    await liveSession.releaseMutationReservations(
      selection.reclaimedMutationIDs,
      timedOut: !selection.reclaimedMutationIDs.isEmpty
    )
    let encodingFailures: [InstantLiveMutationEncodingFailure]
    do {
      encodingFailures = try await liveSession.sendMutations(
        selection.mutations,
        claimToken: selection.claimToken,
        claimedInGeneration: selection.claimedInSessionGeneration
      )
    } catch is InstantClaimedForEndedLiveSession {
      // #653: claimed at save for a session that has ended. Releasing every claim of this runtime would free the open
      // session's; whatever ended the old one released this claim with its others, and this frees it if nothing did.
      await releaseAutomaticOutboxClaimForEndedSession(selection)
      throw InstantClaimedForEndedLiveSession()
    } catch {
      do {
        _ = try await releaseAutomaticOutboxClaimsForDisconnectedSession()
      } catch is CancellationError {
        throw CancellationError()
      } catch let releaseError {
        InstantDiagnostics.shared.record(
          error: releaseError,
          subsystem: "instant-swift-data-core",
          category: "outbox",
          event: "outbox.mutation.send-failure-claim-release-failed",
          message: "Instant could not release durable claims after a live mutation send failed.",
          metadata: [
            "claimTokenPresent": String(selection.claimToken != nil),
            "claimedMutationCount": String(selection.claimedMutationIDs.count),
          ]
        )
      }
      throw error
    }

    do {
      try await persistLiveMutationEncodingFailures(
        encodingFailures,
        failureAttributeRevision: encodingAttributeRevision,
        claimToken: selection.claimToken
      )
    } catch is CancellationError {
      throw CancellationError()
    } catch {
      reportIssue(
        """
        Instant could not record \(encodingFailures.count) quarantined mutation(s), but the connection stays open.

        \(String(describing: error))
        """
      )
    }
    await scheduleLiveMutationDeadlineWake(at: selection.nextClaimDeadlineMilliseconds)
    return selection.shouldContinueImmediately || !encodingFailures.isEmpty
  }

  private func persistLiveMutationEncodingFailures(
    _ failures: [InstantLiveMutationEncodingFailure],
    failureAttributeRevision: Int64?,
    claimToken: String?
  ) async throws {
    guard !failures.isEmpty else { return }
    guard let failureAttributeRevision else {
      throw InstantError(
        code: .persistenceFailed,
        operation: "record live mutation encoding failures",
        message: "Encoding failures did not carry the durable attribute revision they used.",
        recovery: "Retry automatic delivery so the mutation can be classified against a durable schema revision."
      )
    }
    guard let claimToken else {
      throw InstantError(
        code: .persistenceFailed,
        operation: "record live mutation encoding failures",
        message: "Encoding failures did not carry their durable delivery claim token.",
        recovery: "Retry automatic delivery so SQLite can claim the rows again."
      )
    }
    let failuresByMutationID = Dictionary(
      failures.map {
        (
          $0.mutationID,
          InstantMutationFailure(code: .validationFailed, message: $0.message)
        )
      },
      uniquingKeysWith: { _, newest in newest }
    )
    try await enterOperationGateUnlessCancelled(
      operation: "persist live mutation encoding failures"
    )
    do {
      for _ in 0..<5 {
        recordActorHop(.persistence)
        let outboxRevision = try await persistence.currentOutboxRevision()
        guard let application = try await persistence.failOutboxMutationsForDelivery(
          failuresByMutationID,
          failureAttributeRevision: failureAttributeRevision,
          claimToken: claimToken,
          expectedOutboxRevision: outboxRevision
        ) else { continue }
        recordActorHop(.outbox)
        for mutation in application.mutations {
          await publishMutationLifecycle(mutation)
          await outbox.remove(id: mutation.id)
        }
        _ = try? await publishConnectionStatusWithGateHeld()
        await leaveOperationGate()
        return
      }
      throw outboxChangedDuringTransportHydration()
    } catch {
      await leaveOperationGate()
      throw error
    }
  }

  /// A stream reader's observation (not a query's): its source's continuation belongs to the stream content
  /// registry, which ends a reader only when that stream ends, so a forwarding task still stands between them (#394).
  private static func liveObservation<Element: Sendable>(
    _ source: AsyncStream<Element>,
    onTermination: @escaping @Sendable () async -> Void
  ) -> AsyncStream<Element> {
    liveObservationLease(source, onTermination: onTermination).stream
  }

  private static func queryObservationLease(
    _ observation: InstantLiveInfiniteQueryChunkObservationLease<InstantQueryEmission>
  ) -> InstantQueryObservationLease {
    InstantQueryObservationLease(
      stream: observation.stream,
      cancel: observation.cancel
    )
  }

  private static func finishedQueryObservationLease() -> InstantQueryObservationLease {
    .finished()
  }

  private static func liveObservationLease<Element: Sendable>(
    _ source: AsyncStream<Element>,
    onTermination: @escaping @Sendable () async -> Void
  ) -> InstantLiveInfiniteQueryChunkObservationLease<Element> {
    let output = AsyncStream<Element>.makeStream(
      bufferingPolicy: .bufferingNewest(1)
    )
    let census = InstantObservationTaskCensus.current
    census?.taskStarted()
    let task = Task {
      defer { census?.taskFinished() }
      for await emission in source {
        output.continuation.yield(emission)
      }
      output.continuation.finish()
    }
    let termination = InstantLiveObservationTermination(onTermination)
    output.continuation.onTermination = { @Sendable _ in
      task.cancel()
      Task {
        await termination.run()
        await task.value
      }
    }
    let cancel: @Sendable () async -> Void = {
      task.cancel()
      output.continuation.finish()
      await termination.run()
      await task.value
    }
    // The forwarding task holds `output`'s continuation, so `output` never learns that its consumer left. The consumer
    // gets a stream whose storage holds a release token instead: returning out of `for await`, or dropping the stream,
    // ends the observation as an explicit cancel does (#394).
    return InstantLiveInfiniteQueryChunkObservationLease(
      stream: InstantObservationConsumerStream.make(
        output.stream,
        onRelease: { Task { await cancel() } }
      ),
      cancel: cancel
    )
  }

  private func connectionState(
    _ state: InstantConnectionState,
    isAuthenticated: Bool,
    liveSessionIsOpen: Bool
  ) -> InstantConnectionState {
    switch state {
    case .opened, .authenticated:
      if configuration.liveTransport != nil, !liveSessionIsOpen {
        return .closed
      }
      return isAuthenticated ? .authenticated : .opened
    case .connecting, .closed, .errored:
      return state
    }
  }

  @concurrent
  public func authSession() async throws -> InstantAuthSession? {
    try await persistence.loadAuthSession(key: authSessionKey)
  }

  @discardableResult
  @concurrent
  public func syncUserCookieToEndpoint(
    _ session: InstantAuthSession?
  ) async throws -> InstantUserCookieSyncRequest? {
    guard let firstPartyURL = configuration.firstPartyURL else { return nil }

    let syncedAt = configuration.now()
    let request = InstantUserCookieSyncRequest(
      appID: configuration.appID,
      firstPartyURL: firstPartyURL,
      user: session.map(InstantUserCookieSyncUser.init),
      syncedAt: syncedAt
    )
    do {
      try await configuration.userCookieSyncClient.sync(request)
    } catch is CancellationError {
      throw CancellationError()
    } catch {
      // Match Instant's Reactor: endpoint failures are logged there, but the
      // local last-sync marker is still advanced to avoid retry loops.
    }
    // A cancellation-insensitive endpoint can return normally after exact
    // close requested stop. Never convert that late return into a metadata
    // write after the runtime has published its closed boundary.
    try Task.checkCancellation()
    recordActorHop(.persistence)
    try await persistence.saveMetadataValue(
      Self.cookieSyncISOString(from: syncedAt),
      key: appScopedCookieSyncLastUpdatedMetadataKey,
      updatedAt: syncedAt
    )
    return request
  }

  private func syncUserCookieOnStartup() async throws {
    guard configuration.firstPartyURL != nil else { return }

    do {
      recordActorHop(.persistence)
      let lastSynced = try await persistence.loadMetadataValue(
        key: appScopedCookieSyncLastUpdatedMetadataKey
      )
      let lastSyncedMilliseconds = lastSynced.flatMap(Self.cookieSyncMilliseconds(from:)) ?? 0
      let now = configuration.now()
      let shouldSync =
        lastSyncedMilliseconds == 0
        || now.milliseconds - lastSyncedMilliseconds >= Self.cookieSyncIntervalMilliseconds
      guard shouldSync else { return }

      recordActorHop(.persistence)
      let session = try await persistence.loadAuthSession(key: authSessionKey)
      _ = try await syncUserCookieToEndpoint(session)
    } catch is CancellationError {
      throw CancellationError()
    } catch {
      // Match Instant's Reactor startup behavior: cookie sync failures are
      // intentionally non-fatal to runtime bootstrap.
    }
  }

  @concurrent
  public func observeAuthSession() async throws -> AsyncStream<InstantAuthSession?> {
    // #1132: the latest session the writers published (or bootstrap read), handed over in the same turn as any publish:
    // the gate it held was only so a reader could not load the session, lose a race to a writer and register late.
    if let stream = await authSessionObservers.observeLatest() {
      return stream
    }
    await operationGate.enter(writes: [])
    do {
      await configuration.onAuthSessionObservationHoldsOperationGateForTesting?()
      let session = try await persistence.loadAuthSession(key: authSessionKey)
      let stream = await authSessionObservers.observe(current: session)
      await operationGate.leave()
      return stream
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @concurrent
  public func signInAsGuest() async throws -> InstantAuthSession {
    let startedAt = Date()
    InstantDiagnostics.shared.record(
      .info,
      subsystem: "instant-swift-data-core",
      category: "auth",
      event: "guest-auth.started",
      message: "Starting Instant guest authentication.",
      metadata: ["appID": configuration.appID]
    )
    do {
      let now = configuration.now()
      let verification = try await configuration.guestAuthenticator.signIn(
        InstantGuestAuthRequest(
          appID: configuration.appID,
          apiURI: configuration.apiURI,
          signedInAt: now,
          makeID: configuration.makeID
        )
      )
      let session = InstantAuthSession(
        appID: configuration.appID,
        userID: verification.userID,
        refreshToken: verification.refreshToken,
        isGuest: true,
        createdAt: now,
        updatedAt: now,
        email: verification.email,
        imageURL: verification.imageURL,
        type: verification.type ?? .guest
      )
      _ = try await saveGuestUserFields(userID: session.userID, signedInAt: now)
      try await saveAuthSession(session)
      InstantDiagnostics.shared.record(
        .notice,
        subsystem: "instant-swift-data-core",
        category: "auth",
        event: "guest-auth.completed",
        message: "Instant guest authentication completed.",
        metadata: [
          "appID": configuration.appID,
          "userID": session.userID,
          "hasRefreshToken": String(session.refreshToken?.isEmpty == false),
          "durationMilliseconds": String(
            Int64((Date().timeIntervalSince(startedAt) * 1_000).rounded())
          ),
        ]
      )
      return session
    } catch {
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "auth",
        event: "guest-auth.failed",
        message: "Instant guest authentication failed.",
        metadata: [
          "appID": configuration.appID,
          "durationMilliseconds": String(
            Int64((Date().timeIntervalSince(startedAt) * 1_000).rounded())
          ),
        ]
      )
      throw error
    }
  }

  @concurrent
  public func sendMagicCode(email rawEmail: String) async throws -> InstantMagicCodeChallenge {
    let email = try normalizedEmail(rawEmail, operation: "send magic code")
    let now = configuration.now()
    let challenge = try await configuration.magicCodeExchange.send(
      InstantMagicCodeSendRequest(
        appID: configuration.appID,
        apiURI: configuration.apiURI,
        email: email,
        sentAt: now,
        makeID: configuration.makeID
      )
    )

    await operationGate.enter()
    do {
      try await persistence.saveMagicCodeChallenge(challenge, key: magicCodeChallengeKey(email: email))
      await operationGate.leave()
      return challenge
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @concurrent
  public func signInWithMagicCode(
    email rawEmail: String,
    code rawCode: String
  ) async throws -> InstantAuthSession {
    try await signInWithMagicCodeResult(email: rawEmail, code: rawCode).session
  }

  @concurrent
  public func signInWithMagicCodeResult(
    email rawEmail: String,
    code rawCode: String,
    extraFields: [String: InstantValue] = [:]
  ) async throws -> InstantMagicCodeSignInResult {
    let email = try normalizedEmail(rawEmail, operation: "sign in with magic code")
    let code = rawCode.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !code.isEmpty else {
      throw authValidationFailed(
        operation: "sign in with magic code",
        message: "Magic code must not be empty.",
        recovery: "Run 'instant-swift-data auth magic-code send <email>' and enter the returned local verification code."
      )
    }
    let extraFields = try validatedMagicCodeExtraFields(extraFields)

    await operationGate.enter()
    do {
      let key = magicCodeChallengeKey(email: email)
      guard let challenge = try await persistence.loadMagicCodeChallenge(key: key) else {
        throw authValidationFailed(
          operation: "sign in with magic code",
          message: "No pending magic code exists for '\(email)'.",
          recovery: "Run 'instant-swift-data auth magic-code send \(email)' before verifying."
        )
      }
      recordActorHop(.persistence)
      let stateBeforeVerification = try await loadCompactStateSynchronizingStore()
      try validateMagicCodeExtraFieldsSchema(
        extraFields,
        state: stateBeforeVerification
      )
      let now = configuration.now()
      // Upstream `Reactor.signInWithMagicCode` forwards the refresh token only for a guest
      // session, so Instant can upgrade that guest in place or link it to the email's user. A
      // non-guest token has no effect on the server except to fail verification with
      // `record-not-found` once it has been revoked (measured 2026-09-28, #113).
      let currentSession = try await persistence.loadAuthSession(key: authSessionKey)
      let guestRefreshToken = currentSession?.isGuest == true ? currentSession?.refreshToken : nil
      let verification = try await configuration.magicCodeExchange.verify(
        InstantMagicCodeVerifyRequest(
          appID: configuration.appID,
          apiURI: configuration.apiURI,
          email: email,
          code: code,
          challenge: challenge,
          refreshToken: guestRefreshToken,
          extraFields: extraFields,
          verifiedAt: now
        )
      )
      let session = InstantAuthSession(
        appID: configuration.appID,
        userID: verification.userID,
        refreshToken: verification.refreshToken,
        isGuest: false,
        createdAt: now,
        updatedAt: now,
        email: verification.email ?? email,
        imageURL: verification.imageURL,
        type: verification.type ?? .user
      )
      let locallyCreated = try await saveMagicCodeUserFields(
        userID: session.userID,
        email: email,
        extraFields: extraFields,
        verifiedAt: now
      )
      try await persistence.saveAuthSession(session, key: authSessionKey)
      try await persistence.deleteMagicCodeChallenge(key: key)
      roomAuthUserID.set(session.userID)
      await authSessionObservers.yield(session)
      _ = try? await publishConnectionStatusWithGateHeld()
      await operationGate.leave()
      await reconnectAfterAuthChangeIfNeeded()
      _ = try? await syncUserCookieToEndpoint(session)
      return InstantMagicCodeSignInResult(
        session: session,
        created: verification.created ?? locallyCreated
      )
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  private func saveMagicCodeUserFields(
    userID: String,
    email: String,
    extraFields: [String: InstantValue],
    verifiedAt: InstantTimestamp
  ) async throws -> Bool {
    recordActorHop(.persistence)
    let state = try await loadCompactStateSynchronizingStore()
    let attributes = AttributeStore(attributes: state.snapshot.store.attributes)
    let canWriteUsers =
      attributes.namespaces.isEmpty || attributes.namespaces.contains(Self.authUsersNamespace)
    guard canWriteUsers else {
      guard extraFields.isEmpty else {
        throw validationFailed(
          operation: "sign in with magic code",
          namespace: Self.authUsersNamespace,
          message:
            "Cannot write magic-code extra fields because the '$users' namespace is not declared in the local schema.",
          recovery:
            "Declare '$users' attributes before signing in with magic-code extra fields, or omit extra fields for this schema."
        )
      }
      return false
    }

    let authStoreSnapshot = await authoritativeStoreSnapshot(from: state)
    let userExists = authStoreSnapshot.triples.contains { triple in
      triple.entityID == userID && triple.attributeID.hasPrefix(Self.authUsersNamespace + "/")
    }
    guard !userExists else { return false }

    let transactionID = "auth.magic-code.\(configuration.makeID())"
    var operations: [InstantTripleOperation] = [
      .requireEntityMissing(entityID: userID, namespace: Self.authUsersNamespace),
      .insert(
        InstantTriple(
          entityID: userID,
          attributeID: InstantAttribute.primaryKeyID(namespace: Self.authUsersNamespace),
          value: .string(userID),
          txID: transactionID,
          txTime: verifiedAt
        )
      ),
      .insert(
        InstantTriple(
          entityID: userID,
          attributeID: "\(Self.authUsersNamespace)/email",
          value: .string(email),
          txID: transactionID,
          txTime: verifiedAt
        )
      ),
    ]
    for (field, value) in extraFields.sorted(by: { $0.key < $1.key }) {
      operations.append(
        .insert(
          InstantTriple(
            entityID: userID,
            attributeID: "\(Self.authUsersNamespace)/\(field)",
            value: value,
            txID: transactionID,
            txTime: verifiedAt
          )
        )
      )
    }

    // Magic-code verification already owns `operationGate` for the surrounding
    // auth transaction. Its server-style local materialization therefore uses
    // that existing commit boundary instead of entering the normal
    // `serverApplyGate -> operationGate` path in reverse order.
    _ = try await performApplyServerTransaction(
      InstantStoreTransaction(id: transactionID, operations: operations),
      processedTransactionID: transactionID,
      receivedAt: verifiedAt,
      operationGateAlreadyHeld: true
    )
    return !userExists
  }

  private func saveGuestUserFields(
    userID: String,
    signedInAt: InstantTimestamp
  ) async throws -> Bool {
    recordActorHop(.persistence)
    let state = try await loadCompactStateSynchronizingStore()
    let attributes = AttributeStore(attributes: state.snapshot.store.attributes)
    let canWriteUsers =
      attributes.namespaces.isEmpty || attributes.namespaces.contains(Self.authUsersNamespace)
    guard canWriteUsers else { return false }

    let authStoreSnapshot = await authoritativeStoreSnapshot(from: state)
    let userExists = authStoreSnapshot.triples.contains { triple in
      triple.entityID == userID && triple.attributeID.hasPrefix(Self.authUsersNamespace + "/")
    }
    guard !userExists else { return false }

    let transactionID = "auth.guest.\(configuration.makeID())"
    _ = try await applyServerTransaction(
      InstantStoreTransaction(
        id: transactionID,
        operations: [
          .requireEntityMissing(entityID: userID, namespace: Self.authUsersNamespace),
          .insert(
            InstantTriple(
              entityID: userID,
              attributeID: InstantAttribute.primaryKeyID(namespace: Self.authUsersNamespace),
              value: .string(userID),
              txID: transactionID,
              txTime: signedInAt
            )
          ),
        ]
      ),
      processedTransactionID: transactionID,
      receivedAt: signedInAt
    )
    return true
  }

  private func validateMagicCodeExtraFieldsSchema(
    _ extraFields: [String: InstantValue],
    state: InstantPersistenceState
  ) throws {
    guard !extraFields.isEmpty else { return }
    let attributes = AttributeStore(attributes: state.snapshot.store.attributes)
    guard
      attributes.namespaces.isEmpty
        || attributes.namespaces.contains(Self.authUsersNamespace)
    else {
      throw validationFailed(
        operation: "sign in with magic code",
        namespace: Self.authUsersNamespace,
        message:
          "Cannot write magic-code extra fields because the '$users' namespace is not declared in the local schema.",
        recovery:
          "Declare '$users' attributes before signing in with magic-code extra fields, or omit extra fields for this schema."
      )
    }
  }

  private func validatedMagicCodeExtraFields(
    _ extraFields: [String: InstantValue]
  ) throws -> [String: InstantValue] {
    var validated: [String: InstantValue] = [:]
    for (rawField, value) in extraFields {
      let field = rawField.trimmingCharacters(in: .whitespacesAndNewlines)
      guard !field.isEmpty else {
        throw validationFailed(
          operation: "sign in with magic code",
          message: "Magic-code extra field names must not be empty.",
          recovery: "Remove empty extra-field names before signing in."
        )
      }
      guard !field.contains("/") else {
        throw validationFailed(
          operation: "sign in with magic code",
          path: field,
          message: "Magic-code extra field names must not contain '/'.",
          recovery: "Pass field names such as 'username' or 'displayName', not attribute ids."
        )
      }
      guard field != "id", field != "email" else {
        throw validationFailed(
          operation: "sign in with magic code",
          path: field,
          message: "Magic-code extra fields cannot override the managed '\(field)' field.",
          recovery: "Let Instant Swift Data derive the user id and verified email from the auth response."
        )
      }
      switch value {
      case .ref, .lookupRef:
        throw validationFailed(
          operation: "sign in with magic code",
          path: field,
          message: "Magic-code extra fields cannot contain ref values.",
          recovery: "Use JSON-compatible scalar, date, null, or object values for auth extra fields."
        )
      case .null, .string, .number, .bool, .date, .json:
        validated[field] = value
      }
    }
    return validated
  }

  @concurrent
  public func signInWithRefreshToken(
    _ refreshToken: String,
    userID: String? = nil
  ) async throws -> InstantAuthSession {
    let token = refreshToken.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !token.isEmpty else {
      throw authValidationFailed(
        operation: "sign in with token",
        message: "Refresh token must not be empty.",
        recovery: "Pass a refresh token, or use 'instant-swift-data auth guest'."
      )
    }

    let now = configuration.now()
    let trimmedUserID = userID?.trimmingCharacters(in: .whitespacesAndNewlines)
    let normalizedUserID: String?
    if let trimmedUserID, !trimmedUserID.isEmpty {
      normalizedUserID = trimmedUserID
    } else {
      normalizedUserID = nil
    }
    let verification = try await configuration.refreshTokenVerifier.verify(
      InstantRefreshTokenVerificationRequest(
        appID: configuration.appID,
        apiURI: configuration.apiURI,
        refreshToken: token,
        userID: normalizedUserID,
        signedInAt: now,
        makeID: configuration.makeID
      )
    )
    let session = InstantAuthSession(
      appID: configuration.appID,
      userID: verification.userID,
      refreshToken: verification.refreshToken,
      isGuest: verification.type == .guest,
      createdAt: now,
      updatedAt: now,
      email: verification.email,
      imageURL: verification.imageURL,
      type: verification.type
    )
    try await saveAuthSession(session)
    return session
  }

  @concurrent
  public func signInWithIDToken(
    clientName rawClientName: String,
    idToken rawIDToken: String,
    nonce rawNonce: String? = nil
  ) async throws -> InstantAuthSession {
    let clientName = rawClientName.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !clientName.isEmpty else {
      throw authValidationFailed(
        operation: "sign in with id token",
        message: "Client name must not be empty.",
        recovery: "Pass the Instant OAuth client name, for example 'google-ios'."
      )
    }
    let idToken = rawIDToken.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !idToken.isEmpty else {
      throw authValidationFailed(
        operation: "sign in with id token",
        message: "ID token must not be empty.",
        recovery: "Pass the ID token returned by the native OAuth provider."
      )
    }
    let now = configuration.now()
    let refreshToken = try await authSession()?.refreshToken
    let verification = try await configuration.idTokenExchange.signIn(
      InstantIDTokenSignInRequest(
        appID: configuration.appID,
        apiURI: configuration.apiURI,
        clientName: clientName,
        idToken: idToken,
        nonce: rawNonce,
        refreshToken: refreshToken,
        signedInAt: now,
        makeID: configuration.makeID
      )
    )
    let session = InstantAuthSession(
      appID: configuration.appID,
      userID: verification.userID,
      refreshToken: verification.refreshToken,
      isGuest: false,
      createdAt: now,
      updatedAt: now,
      email: verification.email,
      imageURL: verification.imageURL,
      type: verification.type ?? .user
    )
    try await saveAuthSession(session)
    return session
  }

  @concurrent
  public func promoteGuestWithIDToken(
    clientName rawClientName: String,
    idToken rawIDToken: String,
    nonce rawNonce: String? = nil
  ) async throws -> InstantGuestPromotionExchangeResult {
    let clientName = rawClientName.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !clientName.isEmpty else {
      throw authValidationFailed(
        operation: "promote guest with id token",
        message: "Client name must not be empty.",
        recovery: "Pass the Instant OAuth client name, for example 'apple'."
      )
    }
    let idToken = rawIDToken.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !idToken.isEmpty else {
      throw authValidationFailed(
        operation: "promote guest with id token",
        message: "ID token must not be empty.",
        recovery: "Pass the ID token returned by the native OAuth provider."
      )
    }

    await authPromotionGate.enter()
    do {
      try Task.checkCancellation()
      let guest = try await guestPromotionSnapshot()
      let now = configuration.now()
      let verification = try await configuration.idTokenExchange.signIn(
        InstantIDTokenSignInRequest(
          appID: configuration.appID,
          apiURI: configuration.apiURI,
          clientName: clientName,
          idToken: idToken,
          nonce: rawNonce,
          refreshToken: guest.refreshToken,
          signedInAt: now,
          makeID: configuration.makeID
        )
      )
      let session = promotedAuthSession(
        userID: verification.userID,
        refreshToken: verification.refreshToken,
        email: verification.email,
        imageURL: verification.imageURL,
        type: verification.type,
        timestamp: now
      )
      let result = try await commitGuestPromotion(
        guest: guest.session,
        promoted: session,
        linkEvidence: verification.guestPromotionLinkEvidence
      )
      await authPromotionGate.leave()
      return result
    } catch {
      await authPromotionGate.leave()
      throw error
    }
  }

  @concurrent
  public func signInWithOAuth(
    code rawCode: String,
    codeVerifier rawCodeVerifier: String? = nil
  ) async throws -> InstantAuthSession {
    let code = rawCode.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !code.isEmpty else {
      throw authValidationFailed(
        operation: "sign in with oauth",
        message: "OAuth authorization code must not be empty.",
        recovery: "Pass the authorization code returned by the OAuth callback."
      )
    }

    let now = configuration.now()
    // Upstream `Reactor.exchangeCodeForToken` forwards the refresh token only for a guest
    // session, so Instant can upgrade that guest in place or link it to the provider's user.
    // Forwarding a non-guest token has no upstream counterpart; on the magic-code path it made a
    // revoked token fail sign-in (measured 2026-09-28, #113). `signInWithIDToken` forwards any
    // current token because `Reactor.signInWithIdToken` does.
    let currentSession = try await authSession()
    let guestRefreshToken = currentSession?.isGuest == true ? currentSession?.refreshToken : nil
    let verification = try await configuration.oauthExchange.signIn(
      InstantOAuthSignInRequest(
        appID: configuration.appID,
        apiURI: configuration.apiURI,
        code: code,
        codeVerifier: rawCodeVerifier,
        refreshToken: guestRefreshToken,
        signedInAt: now,
        makeID: configuration.makeID
      )
    )
    let session = InstantAuthSession(
      appID: configuration.appID,
      userID: verification.userID,
      refreshToken: verification.refreshToken,
      isGuest: false,
      createdAt: now,
      updatedAt: now,
      email: verification.email,
      imageURL: verification.imageURL,
      type: verification.type ?? .user
    )
    try await saveAuthSession(session)
    return session
  }

  @concurrent
  public func promoteGuestWithOAuth(
    code rawCode: String,
    codeVerifier rawCodeVerifier: String? = nil
  ) async throws -> InstantGuestPromotionExchangeResult {
    let code = rawCode.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !code.isEmpty else {
      throw authValidationFailed(
        operation: "promote guest with oauth",
        message: "OAuth authorization code must not be empty.",
        recovery: "Pass the authorization code returned by the OAuth callback."
      )
    }

    await authPromotionGate.enter()
    do {
      try Task.checkCancellation()
      let guest = try await guestPromotionSnapshot()
      let now = configuration.now()
      let verification = try await configuration.oauthExchange.signIn(
        InstantOAuthSignInRequest(
          appID: configuration.appID,
          apiURI: configuration.apiURI,
          code: code,
          codeVerifier: rawCodeVerifier,
          refreshToken: guest.refreshToken,
          signedInAt: now,
          makeID: configuration.makeID
        )
      )
      let session = promotedAuthSession(
        userID: verification.userID,
        refreshToken: verification.refreshToken,
        email: verification.email,
        imageURL: verification.imageURL,
        type: verification.type,
        timestamp: now
      )
      let result = try await commitGuestPromotion(
        guest: guest.session,
        promoted: session,
        linkEvidence: verification.guestPromotionLinkEvidence
      )
      await authPromotionGate.leave()
      return result
    } catch {
      await authPromotionGate.leave()
      throw error
    }
  }

  private func guestPromotionSnapshot() async throws -> (
    session: InstantAuthSession,
    refreshToken: String
  ) {
    guard let session = try await authSession(), session.isGuest else {
      throw InstantError(
        code: .authFailed,
        operation: "promote guest account",
        message: "Guest promotion requires an active guest session.",
        recovery:
          "Sign in as a guest first, then exchange the provider credential without signing out."
      )
    }
    guard
      let refreshToken = session.refreshToken?.trimmingCharacters(in: .whitespacesAndNewlines),
      !refreshToken.isEmpty
    else {
      throw InstantError(
        code: .authFailed,
        operation: "promote guest account",
        message: "The active guest session has no refresh token to link during provider exchange.",
        recovery: "Create a fresh online guest session before connecting an auth provider."
      )
    }
    return (session, refreshToken)
  }

  private func promotedAuthSession(
    userID: String,
    refreshToken: String?,
    email: String?,
    imageURL: String?,
    type: InstantAuthUserType?,
    timestamp: InstantTimestamp
  ) -> InstantAuthSession {
    InstantAuthSession(
      appID: configuration.appID,
      userID: userID,
      refreshToken: refreshToken,
      isGuest: false,
      createdAt: timestamp,
      updatedAt: timestamp,
      email: email,
      imageURL: imageURL,
      type: type ?? .user
    )
  }

  private func commitGuestPromotion(
    guest: InstantAuthSession,
    promoted: InstantAuthSession,
    linkEvidence: InstantGuestPromotionLinkEvidence?
  ) async throws -> InstantGuestPromotionExchangeResult {
    // The provider exchange has already succeeded and may have consumed a one-time credential.
    // Cancellation can suppress stale UI callbacks, but it must not discard this server result.
    await operationGate.enter()
    do {
      let current = try await persistence.loadAuthSession(key: authSessionKey)
      guard current == guest else {
        let error = InstantError(
          code: .authFailed,
          operation: "promote guest account",
          message:
            "Provider exchange succeeded, but the local auth session changed before promotion could be committed.",
          recovery:
            "Keep the current session and reconcile it with Instant before retrying; the provider credential may already be consumed."
        )
        InstantDiagnostics.shared.record(
          error: error,
          subsystem: "instant-swift-data-core",
          category: "auth",
          event: "guest-promotion.compare-and-swap-diverged",
          message: "Refused to overwrite auth after a successful guest-promotion exchange.",
          metadata: [
            "guestUserID": guest.userID,
            "promotedUserID": promoted.userID,
            "currentUserID": current?.userID ?? "signed-out",
            "currentIsGuest": current.map { String($0.isGuest) } ?? "none",
          ]
        )
        throw error
      }
      try await persistAuthSessionWithGateHeld(promoted)
      await operationGate.leave()
    } catch {
      await operationGate.leave()
      throw error
    }

    recordPersistedAuthSession(promoted)
    await reconnectAfterAuthChangeIfNeeded()
    _ = try? await syncUserCookieToEndpoint(promoted)

    let disposition: InstantGuestPromotionExchangeDisposition
    if promoted.userID == guest.userID {
      disposition = .upgradedInPlace
    } else if linkEvidence == .instantServerAcceptedGuestToken {
      disposition = .linkedToExistingUser
    } else {
      disposition = .identityChangedWithoutVerifiedLink
    }
    return InstantGuestPromotionExchangeResult(
      guestUserID: guest.userID,
      session: promoted,
      disposition: disposition
    )
  }

  public func oauthAuthorizationURL(
    clientName rawClientName: String,
    redirectURL: URL
  ) throws -> URL {
    let clientName = rawClientName.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !clientName.isEmpty else {
      throw authValidationFailed(
        operation: "create oauth authorization URL",
        message: "OAuth client name must not be empty.",
        recovery: "Pass the Instant OAuth client name, for example 'google'."
      )
    }
    guard redirectURL.scheme?.isEmpty == false else {
      throw authValidationFailed(
        operation: "create oauth authorization URL",
        message: "OAuth redirect URL must be absolute.",
        recovery: "Pass the redirect URL registered with the OAuth client."
      )
    }

    var components = try endpointComponents(path: ["runtime", "oauth", "start"])
    components.queryItems = [
      URLQueryItem(name: "app_id", value: configuration.appID),
      URLQueryItem(name: "client_name", value: clientName),
      URLQueryItem(name: "redirect_uri", value: redirectURL.absoluteString),
    ]
    guard let url = components.url else {
      throw endpointFailed(operation: "create oauth authorization URL")
    }
    return url
  }

  public func issuerURI() throws -> URL {
    var components = try endpointComponents(path: ["runtime", configuration.appID])
    components.queryItems = nil
    guard let url = components.url else {
      throw endpointFailed(operation: "create oauth issuer URI")
    }
    return url
  }

  @concurrent
  public func signOut() async throws {
    try await signOut(invalidateToken: true)
  }

  @concurrent
  public func signOut(invalidateToken: Bool = true) async throws {
    let signedOutAt = configuration.now()
    var invalidationRequest: InstantAuthTokenInvalidationRequest?
    await operationGate.enter()
    do {
      let session = try await persistence.loadAuthSession(key: authSessionKey)
      if invalidateToken, let refreshToken = session?.refreshToken {
        invalidationRequest = InstantAuthTokenInvalidationRequest(
          appID: configuration.appID,
          apiURI: configuration.apiURI,
          refreshToken: refreshToken,
          signedOutAt: signedOutAt
        )
      }
      try await persistence.deleteAuthSession(key: authSessionKey)
      roomAuthUserID.set(nil)
      await authSessionObservers.yield(nil)
      _ = try? await publishConnectionStatusWithGateHeld()
      await operationGate.leave()
    } catch {
      await operationGate.leave()
      throw error
    }

    await reconnectAfterAuthChangeIfNeeded()
    _ = try? await syncUserCookieToEndpoint(nil)

    if let invalidationRequest {
      do {
        try await configuration.authTokenInvalidator.invalidate(invalidationRequest)
      } catch {
        // Match Instant's client: failed token invalidation must not undo local sign-out.
      }
    }
  }

  @concurrent
  public func joinRoom(_ room: InstantRoomHandle = .default) async throws -> InstantRoomHandle {
    let room = try validatedRoom(room, operation: "join room")
    if configuration.liveTransport != nil {
      try await liveSession.joinRoom(room, clientEventID: configuration.makeID())
    }
    return room
  }

  @concurrent
  public func leaveRoom(_ room: InstantRoomHandle = .default) async throws -> InstantRoomHandle {
    let room = try validatedRoom(room, operation: "leave room")
    if configuration.liveTransport != nil {
      // Another holder of the room still sees its presence until the last one leaves (#461). Only the last holder's
      // leave sends anything, so a failed send still left the room on this device.
      let left: Bool
      do {
        left = try await liveSession.leaveRoom(room, clientEventID: configuration.makeID())
      } catch {
        await roomPresenceState.forget(room, appID: configuration.appID)
        await roomTopicsState.forget(room)
        throw error
      }
      if left {
        await roomPresenceState.forget(room, appID: configuration.appID)
        await roomTopicsState.forget(room)
      }
    }
    return room
  }

  /// Whether the server has confirmed this runtime's join of `room` on the current connection.
  ///
  /// It turns true on `join-room-ok` (or the room's first presence frame or broadcast) and false when the socket drops
  /// or the room is left, as `Reactor.js` reports `isLoading: !room.isConnected`. While it is false, an empty or
  /// stale presence says nothing about who is in the room. Without a live transport it is always false.
  @concurrent
  public func isRoomJoined(_ room: InstantRoomHandle) async -> Bool {
    guard configuration.liveTransport != nil else { return false }
    return await liveSession.isRoomJoined(room)
  }

  /// Publishes this device's presence in `room`, replacing what it published there before under `userID`.
  ///
  /// With a live transport the presence lives in memory, as `Reactor.js` keeps it: the call updates the room's
  /// observers and hands the values to the socket, without the operation gate or SQLite, so it never waits behind a
  /// local write or a server apply (#461). Without a live transport (the CLI's local cache) it is stored in SQLite, so
  /// a later launch lists it.
  @discardableResult
  @concurrent
  public func setPresence(
    room: InstantRoomHandle,
    userID: String? = nil,
    values: [String: JSONValue]
  ) async throws -> InstantRoomPresenceMember {
    let room = try validatedRoom(room, operation: "set room presence")
    guard configuration.liveTransport != nil else {
      return try await setLocalCachePresence(room: room, userID: userID, values: values)
    }
    let member = InstantRoomPresenceMember(
      appID: configuration.appID,
      room: room,
      userID: try await resolvedRoomUserID(userID, operation: "set room presence"),
      values: values,
      updatedAt: configuration.now()
    )
    let sequence = await roomPresenceState.publish(member)
    try await liveSession.setPresence(
      room: room,
      values: values,
      sequence: sequence,
      clientEventID: configuration.makeID()
    )
    return member
  }

  private func setLocalCachePresence(
    room: InstantRoomHandle,
    userID: String?,
    values: [String: JSONValue]
  ) async throws -> InstantRoomPresenceMember {
    await operationGate.enter()
    do {
      let userID = try await resolvedRoomUserID(userID, operation: "set room presence")
      let member = InstantRoomPresenceMember(
        appID: configuration.appID,
        room: room,
        userID: userID,
        values: values,
        updatedAt: configuration.now()
      )
      try await persistence.saveRoomPresence(member)
      let members = try await persistence.loadRoomPresence(appID: configuration.appID, room: room)
      await roomPresenceObservers.publish(members, for: roomPresenceObservationKey(room))
      await operationGate.leave()
      return member
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @concurrent
  public func roomPresence(room: InstantRoomHandle) async throws -> [InstantRoomPresenceMember] {
    let room = try validatedRoom(room, operation: "list room presence")
    guard configuration.liveTransport != nil else {
      return try await persistence.loadRoomPresence(appID: configuration.appID, room: room)
    }
    return await roomPresenceState.members(in: room, appID: configuration.appID)
  }

  /// Observes `room`'s presence: this device's own and every peer session's, starting with the current members.
  ///
  /// It emits only when the selected part changed: `selection` picks keys, peers, and whether this device's own
  /// presence is included, as `Reactor.js`'s `subscribePresence` options do. With a live transport this takes no
  /// operation gate and reads nothing from SQLite (#461).
  @concurrent
  public func observeRoomPresence(
    room: InstantRoomHandle,
    selection: InstantRoomPresenceSelection = .all
  ) async throws -> AsyncStream<[InstantRoomPresenceMember]> {
    let room = try validatedRoom(room, operation: "observe room presence")
    guard configuration.liveTransport != nil else {
      let stream = try await observeLocalCachePresence(room: room)
      guard selection != .all else { return stream }
      return AsyncStream(bufferingPolicy: .bufferingNewest(1)) { continuation in
        let forwarding = Task {
          for await members in stream {
            continuation.yield(selection.apply(to: members))
          }
          continuation.finish()
        }
        continuation.onTermination = { @Sendable _ in forwarding.cancel() }
      }
    }
    return await roomPresenceState.observe(room, selection: selection, appID: configuration.appID)
  }

  private func observeLocalCachePresence(
    room: InstantRoomHandle
  ) async throws -> AsyncStream<[InstantRoomPresenceMember]> {
    await operationGate.enter()
    do {
      let members = try await persistence.loadRoomPresence(appID: configuration.appID, room: room)
      let stream = await roomPresenceObservers.observe(key: roomPresenceObservationKey(room), current: members)
      await operationGate.leave()
      return stream
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  /// Stops publishing the presence this device published in `room` under `userID`.
  @concurrent
  public func leavePresence(room: InstantRoomHandle, userID: String? = nil) async throws -> String {
    let room = try validatedRoom(room, operation: "leave room presence")
    guard configuration.liveTransport != nil else {
      return try await leaveLocalCachePresence(room: room, userID: userID)
    }
    let userID = try await resolvedRoomUserID(userID, operation: "leave room presence")
    // The session now carries this device's newest remaining publication, or none: peers stop seeing what was
    // withdrawn, and a rejoin after a dropped socket does not announce it again (#461).
    if let withdrawal = await roomPresenceState.withdraw(userID: userID, in: room, appID: configuration.appID) {
      try await liveSession.setPresence(
        room: room,
        values: withdrawal.remaining,
        sequence: withdrawal.sequence,
        clientEventID: configuration.makeID()
      )
    }
    return userID
  }

  private func leaveLocalCachePresence(room: InstantRoomHandle, userID: String?) async throws -> String {
    await operationGate.enter()
    do {
      let userID = try await resolvedRoomUserID(userID, operation: "leave room presence")
      try await persistence.deleteRoomPresence(appID: configuration.appID, room: room, userID: userID)
      let members = try await persistence.loadRoomPresence(appID: configuration.appID, room: room)
      await roomPresenceObservers.publish(members, for: roomPresenceObservationKey(room))
      await operationGate.leave()
      return userID
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  func activeRoomPresenceObservationCount(room: InstantRoomHandle) async throws -> Int {
    let room = try validatedRoom(room, operation: "inspect room presence observers")
    if configuration.liveTransport != nil {
      return await roomPresenceState.observerCount(in: room)
    }
    return await roomPresenceObservers.activeCount(for: roomPresenceObservationKey(room))
  }

  /// Publishes a message on a room topic.
  ///
  /// With a live transport the message is not stored, as in `Reactor.js`: it goes to this runtime's topic observers
  /// and to the socket (queued until the room is joined), without the operation gate or SQLite, so the cost of a
  /// message does not grow with the messages before it (#461). Without a live transport (the CLI's local cache) it is
  /// stored in SQLite, so a later launch lists it.
  @discardableResult
  @concurrent
  public func publishTopicMessage(
    room: InstantRoomHandle,
    topic rawTopic: String,
    userID: String? = nil,
    payload: JSONValue
  ) async throws -> InstantRoomTopicMessage {
    let room = try validatedRoom(room, operation: "publish room topic")
    let topic = try validatedNonEmpty(
      rawTopic,
      label: "Topic",
      operation: "publish room topic",
      recovery: "Pass the room topic name to publish."
    )
    guard configuration.liveTransport != nil else {
      return try await publishLocalCacheTopicMessage(room: room, topic: topic, userID: userID, payload: payload)
    }
    let message = InstantRoomTopicMessage(
      id: configuration.makeID(),
      appID: configuration.appID,
      room: room,
      topic: topic,
      userID: try await resolvedRoomUserID(userID, operation: "publish room topic"),
      payload: payload,
      createdAt: configuration.now()
    )
    await roomTopicsState.record(message)
    try await liveSession.publishTopic(
      room: room,
      topic: topic,
      payload: payload,
      clientEventID: configuration.makeID()
    )
    return message
  }

  private func publishLocalCacheTopicMessage(
    room: InstantRoomHandle,
    topic: String,
    userID: String?,
    payload: JSONValue
  ) async throws -> InstantRoomTopicMessage {
    await operationGate.enter()
    do {
      let userID = try await resolvedRoomUserID(userID, operation: "publish room topic")
      let message = InstantRoomTopicMessage(
        id: configuration.makeID(),
        appID: configuration.appID,
        room: room,
        topic: topic,
        userID: userID,
        payload: payload,
        createdAt: configuration.now()
      )
      try await persistence.saveRoomTopicMessage(message)
      let messages = try await persistence.loadRoomTopicMessages(
        appID: configuration.appID,
        room: room,
        topic: topic,
        limit: nil
      )
      await roomTopicObservers.publish(
        messages,
        for: roomTopicObservationKey(room: room, topic: topic)
      )
      await operationGate.leave()
      return message
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  /// The messages this device published on a room topic, oldest first: with a live transport its most recent
  /// publications in this runtime (at most `InstantRuntimeRoomTopics.recentMessageLimit`); without one, every message
  /// the local cache stored.
  @concurrent
  public func roomTopicMessages(
    room: InstantRoomHandle,
    topic rawTopic: String,
    limit: Int? = nil
  ) async throws -> [InstantRoomTopicMessage] {
    if let limit, limit < 0 {
      throw validationFailed(
        operation: "list room topic",
        message: "Topic message limit must be greater than or equal to 0.",
        recovery: "Pass a non-negative --limit value, or omit --limit to list every local message."
      )
    }
    let room = try validatedRoom(room, operation: "list room topic")
    let topic = try validatedNonEmpty(
      rawTopic,
      label: "Topic",
      operation: "list room topic",
      recovery: "Pass the room topic name to list."
    )
    guard configuration.liveTransport != nil else {
      return try await persistence.loadRoomTopicMessages(
        appID: configuration.appID,
        room: room,
        topic: topic,
        limit: limit
      )
    }
    return await roomTopicsState.published(room: room, topic: topic, limit: limit)
  }

  /// Observes a room topic's recent messages, published here or received, oldest first, starting with the current ones.
  ///
  /// With a live transport each emission holds the topic's most recent messages (at most
  /// `InstantRuntimeRoomTopics.recentMessageLimit`), so a reader that falls behind by fewer loses nothing. To receive
  /// every message exactly once, as a `Reactor.js` topic subscriber does, use `observeRoomTopicEvents(room:topic:)`.
  @concurrent
  public func observeRoomTopicMessages(
    room: InstantRoomHandle,
    topic rawTopic: String
  ) async throws -> AsyncStream<[InstantRoomTopicMessage]> {
    let room = try validatedRoom(room, operation: "observe room topic")
    let topic = try validatedNonEmpty(
      rawTopic,
      label: "Topic",
      operation: "observe room topic",
      recovery: "Pass the room topic name to observe."
    )
    guard configuration.liveTransport != nil else {
      return try await observeLocalCacheTopicMessages(room: room, topic: topic)
    }
    return await roomTopicsState.observeSnapshots(room: room, topic: topic)
  }

  private func observeLocalCacheTopicMessages(
    room: InstantRoomHandle,
    topic: String
  ) async throws -> AsyncStream<[InstantRoomTopicMessage]> {
    await operationGate.enter()
    do {
      let messages = try await persistence.loadRoomTopicMessages(
        appID: configuration.appID,
        room: room,
        topic: topic,
        limit: nil
      )
      let stream = await roomTopicObservers.observe(
        key: roomTopicObservationKey(room: room, topic: topic),
        current: messages
      )
      await operationGate.leave()
      return stream
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  /// Observes each message published here or received on a room topic after this call, once and in order, as a
  /// `Reactor.js` topic subscriber receives each broadcast (`subscribeTopic`). A message this runtime published has a
  /// nil `peerID`. Nothing is stored and nothing is dropped: an observation that stops reading holds every later
  /// message until it ends (#461). Without a live transport no messages arrive.
  @concurrent
  public func observeRoomTopicEvents(
    room: InstantRoomHandle,
    topic rawTopic: String
  ) async throws -> AsyncStream<InstantRoomTopicMessage> {
    let room = try validatedRoom(room, operation: "observe room topic events")
    let topic = try validatedNonEmpty(
      rawTopic,
      label: "Topic",
      operation: "observe room topic events",
      recovery: "Pass the room topic name to observe."
    )
    return await roomTopicsState.observeEvents(room: room, topic: topic)
  }

  func activeRoomTopicObservationCount(
    room: InstantRoomHandle,
    topic rawTopic: String
  ) async throws -> Int {
    let room = try validatedRoom(room, operation: "inspect room topic observers")
    let topic = try validatedNonEmpty(
      rawTopic,
      label: "Topic",
      operation: "inspect room topic observers",
      recovery: "Pass the room topic name to inspect."
    )
    if configuration.liveTransport != nil {
      return await roomTopicsState.observerCount(room: room, topic: topic)
    }
    return await roomTopicObservers.activeCount(
      for: roomTopicObservationKey(room: room, topic: topic)
    )
  }

  /// How many messages the live runtime holds for a topic, for tests: bounded whatever the number of messages (#461).
  func heldRoomTopicMessageCountForTesting(room: InstantRoomHandle, topic: String) async -> Int {
    await roomTopicsState.heldMessageCountForTesting(room: room, topic: topic)
  }

  @concurrent
  public func uploadFile(
    from sourceURL: URL,
    name rawName: String? = nil,
    contentType rawContentType: String? = nil
  ) async throws -> InstantStoredFile {
    let file = try await preparedStoredFile(
      from: sourceURL,
      name: rawName,
      contentType: rawContentType,
      operation: "upload file"
    )
    return try await savePreparedStoredFile(file, contentsOf: sourceURL)
  }

  @concurrent
  public func uploadFileProgress(
    from sourceURL: URL,
    name rawName: String? = nil,
    contentType rawContentType: String? = nil
  ) async throws -> AsyncThrowingStream<InstantFileUploadProgress, Error> {
    try await uploadFileProgressLease(
      from: sourceURL,
      name: rawName,
      contentType: rawContentType
    ).stream
  }

  /// Progress stream lease around a single upload.
  ///
  /// Kept intentionally thin: the prior abortable prepared-operation graph
  /// hung Swift 6.3 SIL `ClosureLifetimeFixup` for tens of minutes on this
  /// 13k-line primary. Reintroduce exact cancel/join on a smaller unit after
  /// InstantRuntime is split.
  @concurrent
  package func uploadFileProgressLease(
    from sourceURL: URL,
    name rawName: String? = nil,
    contentType rawContentType: String? = nil
  ) async throws
    -> InstantManagedStreamLease<AsyncThrowingStream<InstantFileUploadProgress, Error>> {
    let file = try await preparedStoredFile(
      from: sourceURL,
      name: rawName,
      contentType: rawContentType,
      operation: "upload file"
    )
    let totalByteCount = try await persistence.regularFileByteCount(
      at: sourceURL,
      operation: "upload file"
    )
    let output = AsyncThrowingStream<InstantFileUploadProgress, Error>.makeStream(
      bufferingPolicy: .bufferingNewest(2)
    )
    let stream = output.stream
    let continuation = output.continuation
    let task = Task { [weak self] in
      guard let self else {
        continuation.finish()
        return
      }
      continuation.yield(
        InstantFileUploadProgress(
          operationID: file.id,
          appID: file.appID,
          fileID: file.id,
          fileName: file.name,
          contentType: file.contentType,
          state: .loading,
          completedByteCount: 0,
          totalByteCount: totalByteCount,
          progress: 0,
          updatedAt: self.configuration.now()
        )
      )
      do {
        try await self.configuration.onFileUploadProgressLoadingPublishedForTesting?()
        try Task.checkCancellation()
        let savedFile = try await self.savePreparedStoredFile(file, contentsOf: sourceURL)
        try Task.checkCancellation()
        continuation.yield(
          InstantFileUploadProgress(
            operationID: file.id,
            appID: file.appID,
            fileID: file.id,
            fileName: file.name,
            contentType: file.contentType,
            state: .success,
            completedByteCount: savedFile.byteCount,
            totalByteCount: max(totalByteCount, savedFile.byteCount),
            progress: 1,
            file: savedFile,
            updatedAt: self.configuration.now()
          )
        )
        continuation.finish()
      } catch is CancellationError {
        continuation.finish()
      } catch {
        continuation.yield(
          InstantFileUploadProgress(
            operationID: file.id,
            appID: file.appID,
            fileID: file.id,
            fileName: file.name,
            contentType: file.contentType,
            state: .error,
            completedByteCount: 0,
            totalByteCount: totalByteCount,
            progress: 0,
            errorMessage: error.localizedDescription,
            updatedAt: self.configuration.now()
          )
        )
        continuation.finish(throwing: error)
      }
    }
    let lease = InstantManagedStreamLease(
      stream: stream,
      onCancellationRequested: { task.cancel() }
    )
    lease.install {
      task.cancel()
      continuation.finish()
      await task.value
    }
    let cancellationRequest = lease.cancellationRequest
    continuation.onTermination = { @Sendable termination in
      guard case .cancelled = termination else { return }
      cancellationRequest()
    }
    return lease
  }

  private func savePreparedStoredFile(
    _ file: InstantStoredFile,
    contentsOf sourceURL: URL
  ) async throws -> InstantStoredFile {
    try Task.checkCancellation()
    var file = file
    var uploadedPath: String?
    var uploadedRefreshToken: String?
    if let storageTransport {
      let byteCount = try await persistence.regularFileByteCount(
        at: sourceURL,
        operation: "upload file"
      )
      let refreshToken = try await storageRefreshToken(operation: "upload file")
      let response = try await storageTransport.upload(
        InstantStorageUploadRequest(
          appID: configuration.appID,
          apiURI: configuration.apiURI,
          path: file.name,
          sourceURL: sourceURL,
          byteCount: byteCount,
          refreshToken: refreshToken,
          contentType: file.contentType
        )
      )
      file.id = response.id
      file.byteCount = byteCount
      uploadedPath = file.name
      uploadedRefreshToken = refreshToken
    }
    await operationGate.enter(writes: [])
    do {
      // #959: storage holds an uploaded file, so the device keeps its record and no copy, as upstream's
      // `StorageAPI.uploadFile` keeps none. Every upload used to be copied here and kept for good: on one device 3,754
      // files, 25.9 GB of logical size, 10.8 GB of it real blocks. Without storage the copy is the only one.
      let savedFile =
        uploadedPath == nil
        ? try await persistence.saveStoredFile(file, contentsOf: sourceURL)
        : try await persistence.saveUploadedFileRecord(file)
      // Under the gate, so uploads publish in the order they saved.
      await publishStoredFileRecordsIfObserved()
      await operationGate.leave()
      return savedFile
    } catch {
      await operationGate.leave()
      if let storageTransport,
        let uploadedPath,
        let uploadedRefreshToken
      {
        _ = try? await storageTransport.delete(
          InstantStorageDeleteRequest(
            appID: configuration.appID,
            apiURI: configuration.apiURI,
            path: uploadedPath,
            refreshToken: uploadedRefreshToken
          )
        )
      }
      throw error
    }
  }

  private func preparedStoredFile(
    from sourceURL: URL,
    name rawName: String?,
    contentType rawContentType: String?,
    operation: String
  ) async throws -> InstantStoredFile {
    let name = try resolvedFileName(rawName, sourceURL: sourceURL, operation: operation)
    let contentType = rawContentType?
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .nilIfEmpty
    let userID = try await resolvedFileUserID(operation: operation)
    let now = configuration.now()
    return InstantStoredFile(
      id: configuration.makeID(),
      appID: configuration.appID,
      name: name,
      contentType: contentType,
      byteCount: 0,
      localPath: "",
      ownerUserID: userID,
      createdAt: now,
      updatedAt: now
    )
  }

  @concurrent
  public func storedFiles() async throws -> [InstantStoredFile] {
    _ = try await resolvedFileUserID(operation: "list files")
    if storageTransport != nil, configuration.liveTransport != nil {
      do {
        let remote = try await queryOnce(Self.storedFilesQuery).values
        return try await mergedStoredFiles(remoteSnapshots: remote)
      } catch let error as InstantError where error.code == .networkFailed {
        // Preserve Instant's offline-first behavior: a disconnected device can
        // still enumerate files it has already downloaded.
      }
    }
    return try await persistence.loadStoredFiles(appID: configuration.appID)
  }

  @concurrent
  public func storageSnapshot() async throws -> InstantStorageSnapshot {
    await operationGate.enter()
    do {
      let snapshot = try await persistence.storageSnapshot(appID: configuration.appID)
      await operationGate.leave()
      return snapshot
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  /// Gives the local cache's free pages back to the file system with one `VACUUM`, when they are worth it and nothing
  /// else needs the store (#1015).
  ///
  /// SQLite reuses a free page before it grows the file, but never shrinks the file on its own: on one iPhone 676 MB
  /// of a 916 MB cache were free pages. When at least a quarter of the file and 64 MB are free, this rewrites the file
  /// without them. The `VACUUM` writes the live pages three times and holds the store meanwhile, about a second for
  /// 200 MB of live pages on a Mac mini, so every write waits for it: it does not start while the device is hot
  /// (thermal state serious or critical), in Low Power Mode, short of disk for a copy of the live pages and a WAL as
  /// large, or cancelled, or while `hold` gives a reason, such as a recording. It takes the operation gate behind every
  /// other caller, so never while a server apply holds it. `hold` is asked once, before the gate: to stop a compaction
  /// that has already passed it, cancel its task, which the gate's holder checks again before the `VACUUM` starts.
  ///
  /// ```swift
  /// let compaction = try await db.compactLocalCache { recorder.isRecording ? "recording" : nil }
  /// ```
  ///
  /// Success waits for local SQLite work only, never the server.
  @concurrent
  public func compactLocalCache(
    holdingWhile hold: @escaping @Sendable () async -> String? = { nil }
  ) async throws -> InstantLocalCacheCompaction {
    try await compactLocalCache(policy: InstantLocalCacheCompactionPolicy(), holdingWhile: hold)
  }

  @concurrent
  package func compactLocalCache(
    policy: InstantLocalCacheCompactionPolicy,
    holdingWhile hold: @escaping @Sendable () async -> String?
  ) async throws -> InstantLocalCacheCompaction {
    // A first look without the gate: a cache with little free space costs four header reads, and nothing waits.
    recordActorHop(.persistence)
    let before = try await persistence.localCacheFile()
    var compaction = InstantLocalCacheCompaction(outcome: .notNeeded, before: before, after: before)
    guard policy.needsCompaction(before) else { return compaction }
    if let reason = await localCacheCompactionHold(hold, requiredDiskBytes: policy.requiredDiskBytes(before)) {
      compaction.outcome = .held(reason)
      recordLocalCacheCompaction(compaction)
      return compaction
    }
    do {
      try await enterOperationGateUnlessCancelled(priority: .background, writes: [])
    } catch {
      compaction.outcome = .held(.cancelled)
      recordLocalCacheCompaction(compaction)
      return compaction
    }
    do {
      // Again under the gate: a server apply may have held it for seconds, and the device or the app may have changed.
      recordActorHop(.persistence)
      let current = try await persistence.localCacheFile()
      compaction.after = current
      guard policy.needsCompaction(current) else {
        await leaveOperationGate()
        return compaction
      }
      // #1136: the app's hold was asked just before the gate; asking it again here held the gate while it ran (the
      // consuming app's hop to the main actor) as well as during the VACUUM. What may have changed while this waited
      // for the gate and reads at once is read again: cancellation, the device's heat and power, the volume's room.
      if let reason = localCacheCompactionDeviceHold(requiredDiskBytes: policy.requiredDiskBytes(current)) {
        await leaveOperationGate()
        compaction.outcome = .held(reason)
        recordLocalCacheCompaction(compaction)
        return compaction
      }
      operationGate.markHolderPhase("vacuum")
      await configuration.onLocalCacheVacuumStartingForTesting?()
      let started = ContinuousClock.now
      recordActorHop(.persistence)
      compaction.after = try await persistence.run { persistence in
        try persistence.vacuum()
        return try persistence.localCacheFile()
      }
      compaction.vacuumDuration = ContinuousClock.now - started
      await leaveOperationGate()
    } catch {
      await leaveOperationGate()
      throw error
    }
    compaction.outcome = .compacted
    recordLocalCacheCompaction(compaction)
    return compaction
  }

  /// Why the local cache's `VACUUM` must not start now, or nil (#1015): a cancelled task, a hot device, Low Power Mode,
  /// a volume without room for it, or the application's own reason, in that order.
  private func localCacheCompactionHold(
    _ hold: @Sendable () async -> String?,
    requiredDiskBytes: Int64
  ) async -> InstantLocalCacheCompaction.Hold? {
    if let reason = localCacheCompactionDeviceHold(requiredDiskBytes: requiredDiskBytes) { return reason }
    if let reason = await hold() { return .application(reason) }
    return nil
  }

  /// Why the VACUUM must not start now, from what reads at once (#1136): a cancelled task, a hot device, Low Power Mode,
  /// or a volume without room for it. The one check made again under the operation gate.
  private func localCacheCompactionDeviceHold(requiredDiskBytes: Int64) -> InstantLocalCacheCompaction.Hold? {
    if Task.isCancelled { return .cancelled }
    let conditions = configuration.storageMaintenanceConditions(configuration.persistenceURL)
    if conditions.isHot { return .deviceIsHot }
    if conditions.isLowPowerModeEnabled { return .lowPowerMode }
    if let available = conditions.availableDiskBytes, available < requiredDiskBytes {
      return .insufficientDiskSpace(availableBytes: available, requiredBytes: requiredDiskBytes)
    }
    return nil
  }

  private func recordLocalCacheCompaction(_ compaction: InstantLocalCacheCompaction) {
    var metadata = [
      "outcome": compaction.outcome.logDescription,
      "pageSize": String(compaction.before.pageSize),
      "pagesBefore": String(compaction.before.pageCount),
      "freePagesBefore": String(compaction.before.freePageCount),
      "pagesAfter": String(compaction.after.pageCount),
      "freePagesAfter": String(compaction.after.freePageCount),
    ]
    if let vacuumDuration = compaction.vacuumDuration {
      metadata["vacuumMilliseconds"] = String(
        vacuumDuration.components.seconds * 1_000 + vacuumDuration.components.attoseconds / 1_000_000_000_000_000
      )
    }
    let compacted = compaction.outcome == .compacted
    InstantDiagnostics.shared.record(
      compacted ? .notice : .info,
      subsystem: "instant-swift-data-core",
      category: "persistence",
      event: compacted ? "local-cache.compacted" : "local-cache.compaction-held",
      message: compacted
        ? "Rewrote the local cache without its free pages: \(compaction.before.byteCount - compaction.after.byteCount) bytes back to the file system."
        : "Left the local cache's free pages for later: \(compaction.outcome.logDescription).",
      metadata: metadata
    )
  }

  @concurrent
  public func observeStoredFiles() async throws -> AsyncStream<[InstantStoredFile]> {
    if storageTransport != nil, configuration.liveTransport != nil {
      _ = try await resolvedFileUserID(operation: "observe files")
      do {
        _ = try await queryOnce(Self.storedFilesQuery)
      } catch let error as InstantError where error.code == .networkFailed {
        return try await localStoredFilesStream()
      }
      let remoteStream = await observe(Self.storedFilesQuery)
      return AsyncStream { continuation in
        let task = Task {
          for await emission in remoteStream {
            guard !Task.isCancelled else { break }
            do {
              continuation.yield(
                try await self.mergedStoredFiles(remoteSnapshots: emission.values)
              )
            } catch {
              continuation.finish()
              return
            }
          }
          continuation.finish()
        }
        continuation.onTermination = { @Sendable _ in task.cancel() }
      }
    }
    return try await localStoredFilesStream()
  }

  private func localStoredFilesStream() async throws -> AsyncStream<[InstantStoredFile]> {
    await operationGate.enter()
    do {
      _ = try await resolvedFileUserID(operation: "observe files")
      let files = try await persistence.loadStoredFiles(appID: configuration.appID)
      let stream = await storedFilesObservers.observe(
        key: storedFilesObservationKey,
        current: files
      )
      await operationGate.leave()
      return stream
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @concurrent
  public func storedFileContents(
    id rawID: String,
    name rawName: String? = nil
  ) async throws -> InstantStoredFileContents {
    let id = try validatedNonEmpty(
      rawID,
      label: "File id",
      operation: "read file",
      recovery: "Pass the id returned by 'instant-swift-data files list'."
    )
    let requestedName = try rawName.map {
      try validatedNonEmpty(
        $0,
        label: "File name",
        operation: "read file",
        recovery: "Pass the storage path returned when the file was uploaded."
      )
    }

    let userID = try await resolvedFileUserID(operation: "read file")
    if let contents = try await persistence.readStoredFileContents(
      appID: configuration.appID,
      fileID: id
    ) {
      return contents
    }

    guard let storageTransport else {
      throw validationFailed(
        operation: "read file",
        localID: id,
        message: "No downloaded file exists for id '\(id)'.",
        recovery: "Run 'instant-swift-data files list' to inspect available file ids."
      )
    }
    // #959: a file this device recorded without a copy (an upload, an evicted copy) downloads by its stored name.
    let record = try await persistence.loadStoredFile(appID: configuration.appID, fileID: id)
    if let name = requestedName ?? record?.name {
      let refreshToken = try await storageRefreshToken(operation: "read file")
      let data = try await storageTransport.downloadFile(
        InstantStorageFileDownloadRequest(
          appID: configuration.appID,
          apiURI: configuration.apiURI,
          path: name,
          refreshToken: refreshToken
        )
      )
      let now = configuration.now()
      var file =
        record
        ?? InstantStoredFile(
          id: id,
          appID: configuration.appID,
          name: name,
          contentType: nil,
          byteCount: Int64(data.count),
          localPath: "",
          ownerUserID: userID,
          createdAt: now,
          updatedAt: now
        )
      file.name = name
      let saved = try await persistence.saveDownloadedFile(file, data: data)
      await publishStoredFileRecordsIfObserved()
      return InstantStoredFileContents(file: saved, data: data)
    }
    guard configuration.liveTransport != nil else {
      throw validationFailed(
        operation: "read file",
        localID: id,
        message: "No downloaded file exists for id '\(id)'.",
        recovery: "Run 'instant-swift-data files list' to inspect available file ids."
      )
    }
    guard let file = try await remoteStoredFile(id: id), let remoteURL = file.remoteURL else {
      throw validationFailed(
        operation: "read file",
        localID: id,
        message: "No remote file exists for id '\(id)'.",
        recovery: "Run 'instant-swift-data files list' to inspect remote file ids."
      )
    }
    let data = try await storageTransport.download(
      InstantStorageDownloadRequest(url: remoteURL)
    )
    let saved = try await persistence.saveDownloadedFile(file, data: data)
    await publishStoredFileRecordsIfObserved()
    return InstantStoredFileContents(file: saved, data: data)
  }

  /// Downloads a stored file to `destination` without holding it in memory, and returns its record, whose `localPath`
  /// is `destination`.
  ///
  /// The bytes stream from Instant storage to a temporary file, which then moves to `destination`, replacing a file
  /// already there. The library keeps no copy of its own, so `destination` holds the only one. A file this library
  /// already holds (one it uploaded or cached) is copied file to file, with no download.
  ///
  /// ``storedFileContents(id:name:)`` returns the file as `Data` and keeps a cached copy: a recording's 1.96 GB audio
  /// took 4.4 GB of memory and two copies on disk on an iPad (Scribe #454). Use this for anything that is not small.
  ///
  /// ```swift
  /// let file = try await runtime.downloadStoredFile(id: fileID, name: storagePath, to: audioURL)
  /// ```
  ///
  /// Success waits for the download and the move: this reads from the network, unlike `transact`.
  ///
  /// - Parameters:
  ///   - name: the storage path the file was uploaded under. With it, the download asks storage for a signed URL
  ///     directly; without it, the file's remote URL comes from storage's record of that file, a `$files` query on its
  ///     id (#654).
  ///   - destination: a file URL; its directory is created if it does not exist.
  @discardableResult
  @concurrent
  public func downloadStoredFile(
    id rawID: String,
    name rawName: String? = nil,
    to destination: URL
  ) async throws -> InstantStoredFile {
    let id = try validatedNonEmpty(
      rawID,
      label: "File id",
      operation: "download file",
      recovery: "Pass the id returned by 'instant-swift-data files list'."
    )
    let requestedName = try rawName.map {
      try validatedNonEmpty(
        $0,
        label: "File name",
        operation: "download file",
        recovery: "Pass the storage path returned when the file was uploaded."
      )
    }
    guard destination.isFileURL else {
      throw validationFailed(
        operation: "download file",
        localID: id,
        message: "The destination '\(destination.absoluteString)' is not a file URL.",
        recovery: "Pass a file URL in a directory the app can write."
      )
    }

    let userID = try await resolvedFileUserID(operation: "download file")
    let record = try await persistence.loadStoredFile(appID: configuration.appID, fileID: id)
    if var held = record, held.isDownloaded {
      try Self.placeDownloadedFile(copying: URL(fileURLWithPath: held.localPath), at: destination)
      held.localPath = destination.path
      return held
    }

    guard let storageTransport else {
      throw validationFailed(
        operation: "download file",
        localID: id,
        message: "No downloaded file exists for id '\(id)'.",
        recovery: "Run 'instant-swift-data files list' to inspect available file ids."
      )
    }
    // #959: a file this device recorded without a copy (an upload, an evicted copy) downloads by its stored name.
    let name = requestedName ?? record?.name
    let temporaryURL: URL
    var file: InstantStoredFile
    if let name {
      let refreshToken = try await storageRefreshToken(operation: "download file")
      temporaryURL = try await storageTransport.downloadFileToFile(
        InstantStorageFileDownloadRequest(
          appID: configuration.appID,
          apiURI: configuration.apiURI,
          path: name,
          refreshToken: refreshToken
        )
      )
      let now = configuration.now()
      file =
        record
        ?? InstantStoredFile(
          id: id,
          appID: configuration.appID,
          name: name,
          contentType: nil,
          byteCount: 0,
          localPath: "",
          ownerUserID: userID,
          createdAt: now,
          updatedAt: now
        )
      file.name = name
    } else {
      guard configuration.liveTransport != nil else {
        throw validationFailed(
          operation: "download file",
          localID: id,
          message: "No downloaded file exists for id '\(id)'.",
          recovery: "Run 'instant-swift-data files list' to inspect available file ids."
        )
      }
      guard let remote = try await remoteStoredFile(id: id), let remoteURL = remote.remoteURL else {
        throw validationFailed(
          operation: "download file",
          localID: id,
          message: "No remote file exists for id '\(id)'.",
          recovery: "Run 'instant-swift-data files list' to inspect remote file ids."
        )
      }
      temporaryURL = try await storageTransport.downloadToFile(
        InstantStorageDownloadRequest(url: remoteURL)
      )
      file = remote
    }
    do {
      try Self.placeDownloadedFile(moving: temporaryURL, to: destination)
      file.byteCount = try await persistence.regularFileByteCount(
        at: destination,
        operation: "download file"
      )
    } catch {
      try? FileManager.default.removeItem(at: temporaryURL)
      throw error
    }
    file.localPath = destination.path
    return file
  }

  /// Puts a downloaded file at `destination`, replacing a file there, and creates the directory.
  private static func placeDownloadedFile(moving source: URL, to destination: URL) throws {
    do {
      try FileManager.default.createDirectory(
        at: destination.deletingLastPathComponent(),
        withIntermediateDirectories: true
      )
      if FileManager.default.fileExists(atPath: destination.path) {
        _ = try FileManager.default.replaceItemAt(destination, withItemAt: source)
      } else {
        try FileManager.default.moveItem(at: source, to: destination)
      }
    } catch {
      throw InstantError(
        code: .persistenceFailed,
        operation: "download file",
        message: "Could not move the downloaded file to '\(destination.path)': \(error.localizedDescription)",
        recovery: "Check that the destination's directory is writable and has room for the file."
      )
    }
  }

  /// Copies a file this library holds to `destination`, file to file (a clone on APFS), replacing a file there.
  private static func placeDownloadedFile(copying source: URL, at destination: URL) throws {
    do {
      try FileManager.default.createDirectory(
        at: destination.deletingLastPathComponent(),
        withIntermediateDirectories: true
      )
      if FileManager.default.fileExists(atPath: destination.path) {
        try FileManager.default.removeItem(at: destination)
      }
      try FileManager.default.copyItem(at: source, to: destination)
    } catch {
      throw InstantError(
        code: .persistenceFailed,
        operation: "download file",
        message: "Could not copy the stored file '\(source.path)' to '\(destination.path)': \(error.localizedDescription)",
        recovery: "Check that the destination's directory is writable and has room for the file."
      )
    }
  }

  @discardableResult
  @concurrent
  public func deleteStoredFile(id rawID: String) async throws -> InstantStoredFile {
    let id = try validatedNonEmpty(
      rawID,
      label: "File id",
      operation: "delete file",
      recovery: "Pass the id returned by 'instant-swift-data files list'."
    )

    _ = try await resolvedFileUserID(operation: "delete file")
    // #654 (2026-10-24): one file's record, not every file's. The device's own record names the file (an upload always
    // leaves one); else storage's, from a `$files` query on its id, read as the whole list was: offline, it reads as
    // missing. The delete listed every file the account holds (9,455 on one phone, about 27 MB) to find one, and on
    // build 123 that list timed out at 5 s while Scribe removed a chunk whose row could not be written.
    var file = try await persistence.loadStoredFile(appID: configuration.appID, fileID: id)
    if file == nil, storageTransport != nil, configuration.liveTransport != nil {
      do {
        file = try await remoteStoredFile(id: id)
      } catch let error as InstantError where error.code == .networkFailed {
        file = nil
      }
    }
    guard let file else {
      throw validationFailed(
        operation: "delete file",
        localID: id,
        message: "No local or remote file exists for id '\(id)'.",
        recovery: "Run 'instant-swift-data files list' to inspect available file ids."
      )
    }
    do {
      if let storageTransport {
        let refreshToken = try await storageRefreshToken(operation: "delete file")
        _ = try await storageTransport.delete(
          InstantStorageDeleteRequest(
            appID: configuration.appID,
            apiURI: configuration.apiURI,
            path: file.name,
            refreshToken: refreshToken
          )
        )
      }
      _ = try await persistence.deleteStoredFile(
        appID: configuration.appID,
        fileID: id
      )
      await publishStoredFileRecordsIfObserved()
      return file
    } catch {
      throw error
    }
  }

  /// Removes this device's copies of stored files that storage holds, and keeps their records (#959).
  ///
  /// A copy goes only when storage's own record of the file (`$files`, read by id over the open connection) has the
  /// copy's size: the server holds those bytes, so ``downloadStoredFile(id:name:to:)`` can fetch them again by the
  /// name the file was stored under. A copy whose record is missing or has another size stays, and so does every copy
  /// of a client without storage, where it is the only one. Each outcome says what happened and why, with the bytes
  /// the volume got back.
  ///
  /// ```swift
  /// let held = try await runtime.localStoredFiles().filter(\.isDownloaded)
  /// for eviction in try await runtime.evictStoredFiles(ids: held.map(\.id)) { print(eviction.outcome) }
  /// ```
  ///
  /// Success waits for storage's records over the connection, unlike `transact`. With the connection closed this
  /// throws and every copy stays.
  @concurrent
  public func evictStoredFiles(ids rawIDs: [String]) async throws -> [InstantStoredFileEviction] {
    let ids = try rawIDs.map {
      try validatedNonEmpty(
        $0,
        label: "File id",
        operation: "evict files",
        recovery: "Pass the ids of files this device holds, from 'instant-swift-data files list'."
      )
    }
    _ = try await resolvedFileUserID(operation: "evict files")
    // #1104: the records of these ids alone; reading every record to find them decoded 47,393 on a phone's store.
    let records = Dictionary(
      try await persistence.loadStoredFiles(appID: configuration.appID, ids: Set(ids)).map { ($0.id, $0) },
      uniquingKeysWith: { _, newest in newest }
    )
    var outcomes: [String: InstantStoredFileEviction] = [:]
    var held: [InstantStoredFile] = []
    var seen: Set<String> = []
    for id in ids where seen.insert(id).inserted {
      let record = records[id]
      guard var file = record, file.isDownloaded,
        let attributes = try? FileManager.default.attributesOfItem(atPath: file.localPath),
        attributes[.type] as? FileAttributeType == .typeRegular,
        let byteCount = (attributes[.size] as? NSNumber)?.int64Value
      else {
        outcomes[id] = InstantStoredFileEviction(
          id: id,
          name: record?.name ?? "",
          localPath: "",
          byteCount: 0,
          outcome: .kept(.notHeld)
        )
        continue
      }
      file.byteCount = byteCount
      held.append(file)
    }
    func eviction(_ file: InstantStoredFile, _ outcome: InstantStoredFileEviction.Outcome) -> InstantStoredFileEviction {
      InstantStoredFileEviction(
        id: file.id,
        name: file.name,
        localPath: file.localPath,
        byteCount: file.byteCount,
        outcome: outcome
      )
    }
    guard !held.isEmpty else { return ids.compactMap { outcomes[$0] } }
    guard storageTransport != nil else {
      for file in held { outcomes[file.id] = eviction(file, .kept(.noStorage)) }
      return ids.compactMap { outcomes[$0] }
    }
    // Storage's own records, through the open connection only: a cached answer could name a file the server deleted
    // since. 100 ids a query keeps each request small.
    guard configuration.liveTransport != nil, await liveSession.isOpen else {
      throw InstantError(
        code: .networkFailed,
        operation: "evict files",
        message: "The connection is closed, so storage's records of \(held.count) file(s) cannot be read; every copy stays.",
        recovery: "Connect, then evict again."
      )
    }
    var serverByteCounts: [String: Int64] = [:]
    var start = held.startIndex
    while start < held.endIndex {
      let end = held.index(start, offsetBy: 100, limitedBy: held.endIndex) ?? held.endIndex
      let emission = try await queryOnceThroughLive(
        InstantQueryPlan(
          id: "instant.storage.files.evict",
          namespace: "$files",
          filters: [.in(field: "id", values: held[start..<end].map { .string($0.id) })]
        )
      )
      for snapshot in emission.values {
        guard case let .number(size)? = snapshot.values["size"]?.first else { continue }
        serverByteCounts[snapshot.id] = Int64(size)
      }
      start = end
    }
    var evictedCount = 0
    for file in held {
      guard let serverByteCount = serverByteCounts[file.id] else {
        outcomes[file.id] = eviction(file, .kept(.notOnServer))
        continue
      }
      guard serverByteCount == file.byteCount else {
        outcomes[file.id] = eviction(file, .kept(.sizeDiffers(serverByteCount: serverByteCount)))
        continue
      }
      // Measured before the copy goes: the blocks only it holds, which a clone of a file the app keeps barely has.
      let freedByteCount = InstantFileBlocks.privateByteCount(atPath: file.localPath)
      // The copy goes first, outside the store: freeing a long recording's extents is file-system work no query
      // should wait behind. Then the record says so. A failed removal leaves both as they were; a record that could
      // not be written after it names a missing copy, which a read reports loudly instead of returning other bytes.
      let copyURL = URL(fileURLWithPath: file.localPath)
      do {
        try FileManager.default.removeItem(at: copyURL)
      } catch {
        throw InstantError(
          code: .persistenceFailed,
          operation: "evict files",
          message: "Could not remove the stored copy '\(copyURL.path)': \(error.localizedDescription)",
          recovery: "Check the file store's permissions; the copy and its record stay as they were."
        )
      }
      // Its folder (`files/<app>/<file>/`) held only the copy.
      let folder = copyURL.deletingLastPathComponent()
      if (try? FileManager.default.contentsOfDirectory(atPath: folder.path))?.isEmpty == true {
        try? FileManager.default.removeItem(at: folder)
      }
      await operationGate.enter()
      do {
        _ = try await persistence.forgetStoredFileCopy(appID: configuration.appID, fileID: file.id)
        await operationGate.leave()
      } catch {
        await operationGate.leave()
        throw error
      }
      outcomes[file.id] = eviction(file, .evicted(freedByteCount: freedByteCount))
      evictedCount += 1
    }
    if evictedCount > 0 { await publishStoredFileRecordsIfObserved() }
    return ids.compactMap { outcomes[$0] }
  }

  /// The files this device has records of, read from its store alone: the local reader's ``storedFiles()`` (#959).
  package func localStoredFiles() async throws -> [InstantStoredFile] {
    _ = try await resolvedFileUserID(operation: "list files")
    return try await persistence.loadStoredFiles(appID: configuration.appID)
  }

  private static let storedFilesQuery = InstantQueryPlan(
    id: "instant.storage.files",
    namespace: "$files",
    order: .serverCreatedAt
  )

  /// Storage's record of the file `id`, from a `$files` query on that id, which the server answers with that file alone
  /// (#654, #932).
  ///
  /// A read or download by id of a file this device holds no record of used to query every `$files` row and search the
  /// answer. That list grows with everything the account uploads: on build 121 an iPhone's was 9,455 files and about
  /// 27 MB. Its answer outlasted the query's 5 s, landed anyway (a server apply held the operation gate 2.3-5.8 s), and
  /// the next prune dropped the closed result again (3.8-6.0 s), once a minute while a recording's media downloaded.
  private func remoteStoredFile(id: String) async throws -> InstantStoredFile? {
    let emission = try await queryOnce(
      InstantQueryPlan(
        id: "instant.storage.files.by-id",
        namespace: "$files",
        filters: [.equals(field: "id", value: .string(id))]
      )
    )
    return emission.values.first { $0.id == id }.flatMap(remoteStoredFile(from:))
  }

  private func mergedStoredFiles(remoteSnapshots: [InstantEntitySnapshot]) async throws -> [InstantStoredFile] {
    let remote = remoteSnapshots.compactMap(remoteStoredFile(from:))
    let local = try await persistence.loadStoredFiles(appID: configuration.appID)
    var filesByID = Dictionary(uniqueKeysWithValues: remote.map { ($0.id, $0) })
    for var file in local {
      if let discovered = filesByID[file.id] {
        file.name = discovered.name
        file.contentType = discovered.contentType ?? file.contentType
        file.remoteURL = discovered.remoteURL
      }
      filesByID[file.id] = file
    }
    return filesByID.values.sorted {
      ($0.name, $0.id) < ($1.name, $1.id)
    }
  }

  private func remoteStoredFile(from snapshot: InstantEntitySnapshot) -> InstantStoredFile? {
    guard
      let name = snapshot.stringValue(for: "path"),
      let urlString = snapshot.stringValue(for: "url"),
      let url = URL(string: urlString)
    else { return nil }
    let unknownTimestamp = InstantTimestamp(milliseconds: 0)
    return InstantStoredFile(
      id: snapshot.id,
      appID: configuration.appID,
      name: name,
      contentType: snapshot.stringValue(for: "content-type"),
      byteCount: 0,
      localPath: "",
      ownerUserID: "",
      createdAt: unknownTimestamp,
      updatedAt: unknownTimestamp,
      remoteURL: url
    )
  }

  /// Hands the device's file records to the open observations of them (``observeStoredFiles()`` offline or local-only),
  /// reading them only when one is open. Called after a change to the records is written, as the publish always was.
  ///
  /// #1072 (2026-10-24): an upload, a read by id, a delete and an eviction each read every record and decoded it to
  /// publish them, whether an observation was open or not: 4,264 records on one phone, about 3 MB of JSON per upload,
  /// read under the operation gate about eleven times a minute while recording, though Scribe never observes them. A
  /// record that did not decode failed each call after its work was done, and a failed upload deleted the file storage
  /// had just taken. A publish that fails now leaves the call's result alone: the file was stored, read or deleted.
  private func publishStoredFileRecordsIfObserved() async {
    guard await storedFilesObservers.activeCount(for: storedFilesObservationKey) > 0 else { return }
    do {
      let files = try await persistence.loadStoredFiles(appID: configuration.appID)
      await storedFilesObservers.publish(files, for: storedFilesObservationKey)
    } catch {
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "storage",
        event: "stored-files.publish-failed",
        message: "Could not read the device's file records for their observations; they keep their last value.",
        metadata: ["appID": configuration.appID]
      )
    }
  }

  func activeStoredFilesObservationCount() async -> Int {
    await storedFilesObservers.activeCount(for: storedFilesObservationKey)
  }

  private func storageRefreshToken(operation: String) async throws -> String {
    guard let refreshToken = try await persistence.loadAuthSession(key: authSessionKey)?
      .refreshToken?.trimmingCharacters(in: .whitespacesAndNewlines),
      !refreshToken.isEmpty
    else {
      throw InstantError(
        code: .authFailed,
        operation: operation,
        message: "Instant storage requires an authenticated refresh token.",
        recovery: "Sign in before uploading or deleting files."
      )
    }
    return refreshToken
  }

  @concurrent
  public func appendStreamChunk(
    streamID rawStreamID: String,
    payload: JSONValue
  ) async throws -> InstantStreamChunk {
    let streamID = try validatedNonEmpty(
      rawStreamID,
      label: "Stream id",
      operation: "append stream chunk",
      recovery: "Pass a stream id, such as 'chat/lobby'."
    )

    await operationGate.enter()
    do {
      let userID = try await resolvedAuthenticatedUserID(
        operation: "append stream chunk",
        noun: "Stream"
      )
      let chunk = try await persistence.appendStreamChunk(
        appID: configuration.appID,
        streamID: streamID,
        chunkID: configuration.makeID(),
        payload: payload,
        userID: userID,
        createdAt: configuration.now()
      )
      let chunks = try await persistence.loadStreamChunks(
        appID: configuration.appID,
        streamID: streamID,
        limit: nil,
        afterIndex: nil
      )
      await streamChunksObservers.publish(
        chunks,
        for: streamChunksObservationKey(streamID: streamID)
      )
      await operationGate.leave()
      return chunk
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @concurrent
  public func streamChunks(
    streamID rawStreamID: String,
    limit: Int? = nil,
    afterIndex: Int64? = nil
  ) async throws
    -> [InstantStreamChunk]
  {
    if let limit, limit < 0 {
      throw validationFailed(
        operation: "read stream chunks",
        message: "Stream chunk limit must be greater than or equal to 0.",
        recovery: "Pass a non-negative --limit value, or omit --limit to read every local chunk."
      )
    }
    if let afterIndex, afterIndex < 0 {
      throw validationFailed(
        operation: "read stream chunks",
        message: "Stream chunk after-index must be greater than or equal to 0.",
        recovery: "Pass a previously emitted chunk index, or omit afterIndex to read every local chunk."
      )
    }
    let streamID = try validatedNonEmpty(
      rawStreamID,
      label: "Stream id",
      operation: "read stream chunks",
      recovery: "Pass a stream id, such as 'chat/lobby'."
    )

    await operationGate.enter()
    do {
      _ = try await resolvedAuthenticatedUserID(operation: "read stream chunks", noun: "Stream")
      let chunks = try await persistence.loadStreamChunks(
        appID: configuration.appID,
        streamID: streamID,
        limit: limit,
        afterIndex: afterIndex
      )
      await operationGate.leave()
      return chunks
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @concurrent
  public func observeStreamChunks(
    streamID rawStreamID: String,
    afterIndex: Int64? = nil
  ) async throws
    -> AsyncStream<[InstantStreamChunk]>
  {
    if let afterIndex, afterIndex < 0 {
      throw validationFailed(
        operation: "observe stream chunks",
        message: "Stream chunk after-index must be greater than or equal to 0.",
        recovery: "Pass a previously emitted chunk index, or omit afterIndex to observe every local chunk."
      )
    }
    let streamID = try validatedNonEmpty(
      rawStreamID,
      label: "Stream id",
      operation: "observe stream chunks",
      recovery: "Pass a stream id, such as 'chat/lobby'."
    )

    await operationGate.enter()
    do {
      _ = try await resolvedAuthenticatedUserID(
        operation: "observe stream chunks",
        noun: "Stream"
      )
      let chunks = try await persistence.loadStreamChunks(
        appID: configuration.appID,
        streamID: streamID,
        limit: nil,
        afterIndex: nil
      )
      let stream = await streamChunksObservers.observe(
        key: streamChunksObservationKey(streamID: streamID),
        current: chunks
      )
      await operationGate.leave()
      if let afterIndex {
        return Self.streamChunks(after: afterIndex, from: stream)
      }
      return stream
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  private static func streamChunks(
    after afterIndex: Int64,
    from stream: AsyncStream<[InstantStreamChunk]>
  ) -> AsyncStream<[InstantStreamChunk]> {
    let mapped = AsyncStream<[InstantStreamChunk]>.makeStream(bufferingPolicy: .bufferingNewest(1))
    let task = Task {
      for await chunks in stream {
        mapped.continuation.yield(chunks.filter { $0.index > afterIndex })
      }
      mapped.continuation.finish()
    }
    mapped.continuation.onTermination = { @Sendable _ in
      task.cancel()
    }
    return mapped.stream
  }

  @concurrent
  public func createStream(clientID rawClientID: String) async throws -> InstantStreamMetadata {
    let clientID = try validatedNonEmpty(
      rawClientID,
      label: "Stream client id",
      operation: "create stream",
      recovery: "Pass a stable, unique client id for the writer."
    )

    await operationGate.enter()
    do {
      let userID = try await resolvedAuthenticatedUserID(operation: "create stream", noun: "Stream")
      // The reconnect token lets this device restart the server's copy after any reconnect or relaunch (#329): the
      // server accepts a restart of an existing client id only with it (`session.clj` `handle-start-stream!`).
      let metadata: InstantStreamMetadata
      let startsLater: Bool
      if configuration.liveTransport != nil, await liveSession.isOpen {
        let reconnectToken = configuration.makeID()
        let started = try await liveSession.startStream(
          clientID: clientID,
          reconnectToken: reconnectToken,
          clientEventID: configuration.makeID()
        )
        guard started.clientID == clientID, started.offset == 0 else {
          throw InstantError(
            code: .decodeFailed,
            operation: "start Instant live stream",
            path: "offset",
            serverEventID: started.clientEventID,
            message:
              "Instant acknowledged client id '\(started.clientID)' at byte offset \(started.offset), expected '\(clientID)' at 0.",
            recovery: "Use a new client id, or reconnect the existing writer with its original token."
          )
        }
        metadata = try await persistence.ensureWrittenStreamMetadata(
          appID: configuration.appID,
          streamID: started.streamID,
          clientID: clientID,
          reconnectToken: reconnectToken,
          userID: userID,
          createdAt: configuration.now()
        )
        startsLater = false
      } else {
        // Offline the stream has only its client id until the server assigns one, so this device names it by a local
        // id, and the server's copy starts by the client id once a connection opens (ADR 0017).
        metadata = try await persistence.createWrittenStream(
          appID: configuration.appID,
          streamID: configuration.makeID(),
          clientID: clientID,
          userID: userID,
          createdAt: configuration.now()
        )
        startsLater = true
      }
      await operationGate.leave()
      // A connection that opened while this ran may have looked for streams to start before this one existed.
      if startsLater, configuration.liveTransport != nil, await liveSession.isOpen {
        startStreamWriterCatchUp()
      }
      return metadata
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @concurrent
  public func streamMetadata(streamID rawStreamID: String) async throws -> InstantStreamMetadata {
    let streamID = try validatedNonEmpty(
      rawStreamID,
      label: "Stream id",
      operation: "read stream metadata",
      recovery: "Pass the persistent stream id returned by createStream(clientID:)."
    )

    await operationGate.enter()
    do {
      _ = try await resolvedAuthenticatedUserID(operation: "read stream metadata", noun: "Stream")
      guard let metadata = try await persistence.loadStreamMetadata(
        appID: configuration.appID,
        streamID: streamID
      ) else {
        throw streamNotFound(
          operation: "read stream metadata",
          localID: streamID,
          recovery: "Create the stream first, or read by the matching client id."
        )
      }
      await operationGate.leave()
      return metadata
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @concurrent
  public func streamMetadata(clientID rawClientID: String) async throws -> InstantStreamMetadata {
    let clientID = try validatedNonEmpty(
      rawClientID,
      label: "Stream client id",
      operation: "read stream metadata",
      recovery: "Pass the client id used when creating the stream."
    )

    await operationGate.enter()
    do {
      _ = try await resolvedAuthenticatedUserID(operation: "read stream metadata", noun: "Stream")
      guard let metadata = try await persistence.loadStreamMetadata(
        appID: configuration.appID,
        clientID: clientID
      ) else {
        throw streamNotFound(
          operation: "read stream metadata",
          localID: clientID,
          recovery: "Create the stream first, or read by the persistent stream id."
        )
      }
      await operationGate.leave()
      return metadata
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @concurrent
  public func appendStreamContent(
    streamID rawStreamID: String,
    content: String,
    expectedOffset: Int64? = nil
  ) async throws -> InstantStreamContentAppend {
    let streamID = try validatedNonEmpty(
      rawStreamID,
      label: "Stream id",
      operation: "append stream content",
      recovery: "Pass the persistent stream id returned by createStream(clientID:)."
    )
    try validateStreamByteOffset(expectedOffset, operation: "append stream content")

    await operationGate.enter()
    do {
      let userID = try await resolvedAuthenticatedUserID(
        operation: "append stream content",
        noun: "Stream"
      )
      guard let append = try await persistence.appendStreamContent(
        appID: configuration.appID,
        streamID: streamID,
        chunkID: configuration.makeID(),
        content: content,
        expectedOffset: expectedOffset,
        userID: userID,
        createdAt: configuration.now()
      ) else {
        throw streamNotFound(
          operation: "append stream content",
          localID: streamID,
          recovery: "Create the stream before appending content."
        )
      }
      try await liveSession.appendStream(
        streamID: streamID,
        chunks: [content],
        offset: append.offset,
        clientEventID: configuration.makeID()
      )
      try await publishStreamContent(.appended(append.chunk, metadata: append.metadata))
      await operationGate.leave()
      return append
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @concurrent
  public func closeStream(
    streamID rawStreamID: String,
    abortReason rawAbortReason: String? = nil
  ) async throws -> InstantStreamMetadata {
    let streamID = try validatedNonEmpty(
      rawStreamID,
      label: "Stream id",
      operation: "close stream",
      recovery: "Pass the persistent stream id returned by createStream(clientID:)."
    )
    let abortReason = rawAbortReason?
      .trimmingCharacters(in: .whitespacesAndNewlines)
    let normalizedAbortReason = abortReason?.isEmpty == true ? nil : abortReason

    await operationGate.enter()
    do {
      _ = try await resolvedAuthenticatedUserID(operation: "close stream", noun: "Stream")
      guard let metadata = try await persistence.closeStream(
        appID: configuration.appID,
        streamID: streamID,
        abortReason: normalizedAbortReason,
        updatedAt: configuration.now()
      ) else {
        throw streamNotFound(
          operation: "close stream",
          localID: streamID,
          recovery: "Create the stream before closing it."
        )
      }
      // Live, this waits for the server's terminal flush, as before. Otherwise the close is durable and the writer's
      // catch-up sends it once the server has every byte (#329).
      if try await liveSession.finishStream(
        streamID: streamID,
        offset: metadata.size ?? 0,
        abortReason: normalizedAbortReason,
        clientEventID: configuration.makeID()
      ) {
        try await persistence.recordStreamWriterDelivered(appID: configuration.appID, streamID: streamID)
      }
      try await publishStreamContent(.closed(metadata))
      await operationGate.leave()
      return metadata
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @concurrent
  public func streamContent(
    streamID rawStreamID: String,
    byteOffset: Int64 = 0
  ) async throws -> InstantStreamContentRead {
    let streamID = try validatedNonEmpty(
      rawStreamID,
      label: "Stream id",
      operation: "read stream content",
      recovery: "Pass a persistent stream id."
    )
    try validateStreamByteOffset(byteOffset, operation: "read stream content")

    await operationGate.enter()
    do {
      _ = try await resolvedAuthenticatedUserID(operation: "read stream content", noun: "Stream")
      guard let read = try await persistence.loadStreamContent(
        appID: configuration.appID,
        streamID: streamID,
        byteOffset: byteOffset
      ) else {
        throw streamNotFound(
          operation: "read stream content",
          localID: streamID,
          recovery: "Create the stream first, or read by the matching client id."
        )
      }
      await operationGate.leave()
      return read
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @concurrent
  public func streamContent(
    clientID rawClientID: String,
    byteOffset: Int64 = 0
  ) async throws -> InstantStreamContentRead {
    let clientID = try validatedNonEmpty(
      rawClientID,
      label: "Stream client id",
      operation: "read stream content",
      recovery: "Pass the client id used when creating the stream."
    )
    try validateStreamByteOffset(byteOffset, operation: "read stream content")

    await operationGate.enter()
    do {
      _ = try await resolvedAuthenticatedUserID(operation: "read stream content", noun: "Stream")
      guard let read = try await persistence.loadStreamContent(
        appID: configuration.appID,
        clientID: clientID,
        byteOffset: byteOffset
      ) else {
        throw streamNotFound(
          operation: "read stream content",
          localID: clientID,
          recovery: "Create the stream first, or read by the persistent stream id."
        )
      }
      await operationGate.leave()
      return read
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @concurrent
  public func observeStreamContent(
    streamID rawStreamID: String,
    byteOffset: Int64 = 0
  ) async throws -> AsyncStream<InstantStreamContentRead> {
    let streamID = try validatedNonEmpty(
      rawStreamID,
      label: "Stream id",
      operation: "observe stream content",
      recovery: "Pass a persistent stream id."
    )
    try validateStreamByteOffset(byteOffset, operation: "observe stream content")

    await operationGate.enter()
    do {
      _ = try await resolvedAuthenticatedUserID(operation: "observe stream content", noun: "Stream")
      let read = try await persistence.loadStreamContent(
        appID: configuration.appID,
        streamID: streamID,
        byteOffset: byteOffset
      )
      if read == nil, configuration.liveTransport == nil {
        throw streamNotFound(
          operation: "observe stream content",
          localID: streamID,
          recovery: "Create the stream first, or observe by the matching client id."
        )
      }
      let stream = await streamContentObservers.observe(
        key: streamContentObservationKey(streamID: streamID),
        byteOffset: byteOffset,
        current: read
      )
      await operationGate.leave()
      return await liveStreamContentObservation(
        stream,
        key: Self.liveStreamReaderKey(.streamID(streamID), byteOffset: byteOffset),
        streamID: streamID,
        initialRead: read,
        initialByteOffset: read.map { $0.byteOffset + $0.byteCount } ?? byteOffset
      )
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @concurrent
  public func observeStreamContent(
    clientID rawClientID: String,
    byteOffset: Int64 = 0
  ) async throws -> AsyncStream<InstantStreamContentRead> {
    let clientID = try validatedNonEmpty(
      rawClientID,
      label: "Stream client id",
      operation: "observe stream content",
      recovery: "Pass the client id used when creating the stream."
    )
    try validateStreamByteOffset(byteOffset, operation: "observe stream content")

    await operationGate.enter()
    do {
      _ = try await resolvedAuthenticatedUserID(operation: "observe stream content", noun: "Stream")
      let read = try await persistence.loadStreamContent(
        appID: configuration.appID,
        clientID: clientID,
        byteOffset: byteOffset
      )
      if read == nil, configuration.liveTransport == nil {
        throw streamNotFound(
          operation: "observe stream content",
          localID: clientID,
          recovery: "Create the stream first, or observe by the persistent stream id."
        )
      }
      let stream = await streamContentObservers.observe(
        key: streamContentObservationKey(clientID: clientID),
        byteOffset: byteOffset,
        current: read
      )
      await operationGate.leave()
      return await liveStreamContentObservation(
        stream,
        key: Self.liveStreamReaderKey(.clientID(clientID), byteOffset: byteOffset),
        clientID: clientID,
        initialRead: read,
        initialByteOffset: read.map { $0.byteOffset + $0.byteCount } ?? byteOffset
      )
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  /// The live reader's registration key for the observations of one stream from one byte offset; they share a reader.
  static func liveStreamReaderKey(_ selector: InstantStreamContentSelector, byteOffset: Int64) -> String {
    switch selector {
    case let .streamID(streamID): "stream-id:\(streamID):\(byteOffset)"
    case let .clientID(clientID): "client-id:\(clientID):\(byteOffset)"
    }
  }

  /// Ends the observations behind a reader whose subscription the server refused, as upstream `Stream.ts`
  /// `onRecieveError` closes the reader's iterator. A stream content observation is a non-throwing `AsyncStream`, so
  /// the refusal ends iteration (a caller waiting for `done` sees the stream end without it), and is logged here.
  private func endStreamContentObservations(
    ofRefusedReader readerKey: String,
    error: InstantLiveErrorMessage
  ) async {
    await streamContentObservers.finish { key, byteOffset in
      Self.liveStreamReaderKey(key.selector, byteOffset: byteOffset) == readerKey
    }
    InstantDiagnostics.shared.record(
      .warning,
      subsystem: "instant-swift-data-core",
      category: "stream",
      event: "stream.subscription-refused",
      message: "Instant refused a stream subscription, so the observations of that stream ended.",
      metadata: [
        "reader": readerKey,
        "errorMessage": error.message,
        "serverStatus": error.status.map(String.init) ?? "",
        "serverType": error.type ?? "",
      ],
      correlationID: error.clientEventID
    )
  }

  /// Starts the catch-up of the streams this device writes, or runs it again once the current pass ends.
  private func startStreamWriterCatchUp() {
    guard configuration.liveTransport != nil else { return }
    _ = streamWriterCatchUpOwner.start(
      priority: configuration.liveSyncTaskPriority,
      restartIfRunning: true
    ) { [weak self] in
      await self?.catchUpStreamWriters()
    }
  }

  /// Sends the server what it lacks of every stream this device writes, in the order the streams were created (#329).
  ///
  /// Upstream `Stream.ts` starts a write stream when the socket authenticates (`start`, through
  /// `Reactor.js` `_trySendAuthed`) and restarts it after every reconnect (`onConnectionReconnect`): `start-stream`
  /// with the writer's client id and reconnect token, then the chunks the server has not flushed, then the close.
  /// Swift keeps the content and the token in SQLite, so this pass covers streams written offline, appends and closes
  /// made while the socket was down, and a relaunch in between. It ends at the first transport failure; the next
  /// connection runs it again.
  private func catchUpStreamWriters() async {
    let writers: [InstantStreamWriterRecord]
    do {
      // Only the signed-in user's streams: the connection authenticates as that user, and the server would make
      // another user's stream theirs.
      guard let userID = try await persistence.loadAuthSession(key: authSessionKey)?.userID else { return }
      writers = try await persistence.loadStreamWritersAwaitingServer(appID: configuration.appID, userID: userID)
    } catch {
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "stream",
        event: "stream.writer-catch-up-failed",
        message: "Instant could not load the streams this device writes."
      )
      return
    }
    for writer in writers {
      guard !Task.isCancelled else { return }
      do {
        try await catchUpStreamWriter(writer)
      } catch let refusal as InstantStreamWriterRefusal {
        // The server refuses a restart of a stream it holds closed (`session.clj` `handle-start-stream!`): its close
        // was flushed before this device recorded that, and the server has the whole stream.
        if refusal.message.contains("Stream is closed") {
          try? await persistence.recordStreamWriterDelivered(appID: configuration.appID, streamID: writer.streamID)
          continue
        }
        // Upstream errors the write stream for good (`onRecieveError`, start-stream); recording the refusal keeps
        // every later connection from asking again.
        try? await persistence.recordStreamWriterRefused(
          appID: configuration.appID,
          streamID: writer.streamID,
          message: refusal.message
        )
        InstantDiagnostics.shared.record(
          .warning,
          subsystem: "instant-swift-data-core",
          category: "stream",
          event: "stream.writer-start-refused",
          message: "Instant refused to start a stream this device wrote, so it stays on this device only.",
          metadata: [
            "streamID": writer.streamID,
            "clientID": writer.clientID,
            "errorMessage": refusal.message,
          ]
        )
      } catch {
        InstantDiagnostics.shared.record(
          .debug,
          subsystem: "instant-swift-data-core",
          category: "stream",
          event: "stream.writer-catch-up-interrupted",
          message: "A stream this device writes stopped catching up with the connection; the next one resumes it.",
          metadata: [
            "streamID": writer.streamID,
            "errorMessage": String(describing: error),
          ]
        )
        return
      }
    }
  }

  private func catchUpStreamWriter(_ writer: InstantStreamWriterRecord) async throws {
    let reconnectToken: String
    if let stored = writer.reconnectToken {
      reconnectToken = stored
    } else {
      // A stream written offline gets its token at its first start. It is stored before it is sent, so every later
      // restart, after a reconnect or a relaunch, presents the same one.
      reconnectToken = configuration.makeID()
      try await persistence.recordStreamWriterReconnectToken(
        appID: configuration.appID,
        streamID: writer.streamID,
        reconnectToken: reconnectToken
      )
    }
    let startEventID = configuration.makeID()
    let restart: InstantStreamWriterRestart
    do {
      guard let restarted = try await liveSession.restartStreamWriter(
        localStreamID: writer.streamID,
        clientID: writer.clientID,
        reconnectToken: reconnectToken,
        clientEventID: startEventID
      ) else {
        return
      }
      restart = restarted
    } catch let error as InstantError
      where error.operation == "start Instant live stream" && error.serverEventID == startEventID
    {
      throw InstantStreamWriterRefusal(message: error.message)
    }
    if writer.serverStreamID != restart.serverStreamID {
      try await persistence.recordStreamWriterServerStreamID(
        appID: configuration.appID,
        streamID: writer.streamID,
        serverStreamID: restart.serverStreamID
      )
    }
    // Upstream `discardFlushed` drops what the server already flushed and resends the rest from there.
    var sentEnd = restart.serverOffset
    while true {
      let chunks = try await persistence.loadStreamContentChunks(
        appID: configuration.appID,
        streamID: writer.streamID,
        endingAfter: sentEnd,
        limit: Self.streamWriterCatchUpPageSize
      )
      for chunk in chunks {
        try await liveSession.sendStreamWriterCatchUp(
          localStreamID: writer.streamID,
          content: try Self.streamContent(of: chunk, from: sentEnd),
          offset: sentEnd,
          generation: restart.generation,
          clientEventID: configuration.makeID()
        )
        sentEnd = chunk.offset + chunk.byteCount
      }
      guard chunks.count < Self.streamWriterCatchUpPageSize else { continue }
      let metadata = try await persistence.loadStreamMetadata(appID: configuration.appID, streamID: writer.streamID)
      switch try await liveSession.endStreamWriterCatchUp(
        localStreamID: writer.streamID,
        through: sentEnd,
        closedLocally: metadata?.done == true,
        abortReason: metadata?.abortReason,
        generation: restart.generation,
        clientEventID: configuration.makeID()
      ) {
      case .appendedMore:
        continue
      case .live:
        return
      case let .closing(flushes):
        let flushed = try await instantLiveWithTimeout(
          operation: "finish Instant live stream",
          timeoutMilliseconds: instantLiveOperationTimeoutMilliseconds
        ) {
          var iterator = flushes.makeAsyncIterator()
          return try await iterator.next()
        }
        if flushed?.done == true {
          try await persistence.recordStreamWriterDelivered(appID: configuration.appID, streamID: writer.streamID)
        }
        return
      }
    }
  }

  private static let streamWriterCatchUpPageSize = 32

  /// The part of `chunk` at and after `offset`. The server flushes whole chunks, so a restart's offset falls between
  /// chunks; a chunk it splits must still split at a UTF-8 boundary.
  private static func streamContent(of chunk: InstantStreamContentChunk, from offset: Int64) throws -> String {
    guard offset > chunk.offset else { return chunk.content }
    let remaining = Data(chunk.content.utf8).dropFirst(Int(offset - chunk.offset))
    guard let content = String(data: remaining, encoding: .utf8) else {
      throw InstantStreamWriterRefusal(
        message: "The server's offset \(offset) splits a UTF-8 character in the stored chunk at \(chunk.offset)."
      )
    }
    return content
  }

  private func liveStreamContentObservation(
    _ stream: AsyncStream<InstantStreamContentRead>,
    key: String,
    clientID: String? = nil,
    streamID: String? = nil,
    initialRead: InstantStreamContentRead?,
    initialByteOffset: Int64
  ) async -> AsyncStream<InstantStreamContentRead> {
    guard configuration.liveTransport != nil else { return stream }
    if let initialRead {
      // A done stream changes no more, so its observation ends after the stored read (upstream closes a reader at
      // done). A stream this device writes holds every byte here and reaches the server through its writer (#329);
      // a subscription would only echo it back, and a stream written offline is unknown to the server by this id.
      if initialRead.done { return stream }
      if (try? await persistence.isWrittenStream(
        appID: configuration.appID,
        streamID: initialRead.metadata.id
      )) == true {
        return stream
      }
    }
    let observationID = UUID()
    do {
      try await liveSession.registerStreamReader(
        key: key,
        observationID: observationID,
        clientID: clientID,
        streamID: streamID,
        initialByteOffset: initialByteOffset,
        clientEventID: configuration.makeID()
      )
    } catch {
      recordLiveOperationFailure(
        error,
        category: "stream",
        event: "stream-reader.registration-failed",
        message: "Could not register a live Instant stream reader."
      )
    }
    return Self.liveObservation(stream) { [weak self] in
      guard let self else { return }
      do {
        try await self.liveSession.unregisterStreamReader(
          key: key,
          observationID: observationID,
          clientEventID: self.configuration.makeID()
        )
      } catch {
        self.recordLiveOperationFailure(
          error,
          category: "stream",
          event: "stream-reader.unregister-failed",
          message: "Could not unregister a live Instant stream reader."
        )
      }
    }
  }

  /// Deletes the reader whose subscription delivered the stream's end, as upstream `Stream.ts` `onStreamAppend` does
  /// at done, so no reconnect subscribes it again and no unsubscribe follows. Its observations already ended with
  /// the done read; this ends any that could not take it.
  private func retireFinishedStreamReader(_ append: InstantLiveStreamAppend) async {
    guard let readerKey = await liveSession.retireFinishedStreamReader(clientEventID: append.clientEventID)
    else { return }
    await streamContentObservers.finish { key, byteOffset in
      Self.liveStreamReaderKey(key.selector, byteOffset: byteOffset) == readerKey
    }
  }

  func activeStreamChunksObservationCount(streamID rawStreamID: String) async throws -> Int {
    let streamID = try validatedNonEmpty(
      rawStreamID,
      label: "Stream id",
      operation: "inspect stream observers",
      recovery: "Pass a stream id to inspect."
    )
    return await streamChunksObservers.activeCount(
      for: streamChunksObservationKey(streamID: streamID)
    )
  }

  func activeStreamContentObservationCount(streamID rawStreamID: String) async throws -> Int {
    let streamID = try validatedNonEmpty(
      rawStreamID,
      label: "Stream id",
      operation: "inspect stream content observers",
      recovery: "Pass a stream id to inspect."
    )
    return await streamContentObservers.activeCount(
      for: streamContentObservationKey(streamID: streamID)
    )
  }

  @concurrent
  public func createShare(
    rootNamespace rawRootNamespace: String,
    rootID rawRootID: String
  ) async throws -> InstantShareSnapshot {
    let rootNamespace = try validatedNonEmpty(
      rawRootNamespace,
      label: "Share root namespace",
      operation: "create share",
      recovery: "Pass the namespace of the root record to share, such as 'remindersLists'."
    )
    let rootID = try validatedNonEmpty(
      rawRootID,
      label: "Share root id",
      operation: "create share",
      recovery: "Pass the id of the root record to share."
    )

    await operationGate.enter()
    do {
      let userID = try await resolvedAuthenticatedUserID(operation: "create share", noun: "Share")
      let activeRootShares = try await persistence.loadActiveShareSnapshots(
        appID: configuration.appID,
        rootNamespace: rootNamespace,
        rootID: rootID
      )
      if let activeRootShare = activeRootShares.first {
        guard activeRootShare.share.ownerUserID == userID else {
          throw shareRootOwnershipPermissionRejected(snapshot: activeRootShare, userID: userID)
        }
        throw duplicateShareRejected(snapshot: activeRootShare)
      }
      let now = configuration.now()
      let shareID = configuration.makeID()
      let share = InstantShare(
        id: shareID,
        appID: configuration.appID,
        rootNamespace: rootNamespace,
        rootID: rootID,
        ownerUserID: userID,
        token: "local-share-\(configuration.makeID())",
        createdAt: now,
        updatedAt: now
      )
      let membership = InstantShareMembership(
        appID: configuration.appID,
        shareID: shareID,
        userID: userID,
        role: .owner,
        acceptedAt: now
      )
      let snapshot = try await persistence.createShare(share, ownerMembership: membership)
      for membership in snapshot.memberships where !membership.isRevoked {
        try await publishShares(for: membership.userID)
      }
      await operationGate.leave()
      return snapshot
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @concurrent
  public func acceptShare(token rawToken: String) async throws -> InstantShareSnapshot {
    let token = try validatedNonEmpty(
      rawToken,
      label: "Share token",
      operation: "accept share",
      recovery: "Pass the token printed by 'instant-swift-data shares create'."
    )

    await operationGate.enter()
    do {
      let userID = try await resolvedAuthenticatedUserID(operation: "accept share", noun: "Share")
      guard
        let snapshot = try await persistence.acceptShare(
          appID: configuration.appID,
          token: token,
          userID: userID,
          acceptedAt: configuration.now()
        )
      else {
        throw shareNotFound(operation: "accept share", localID: token)
      }
      for membership in snapshot.memberships where !membership.isRevoked {
        try await publishShares(for: membership.userID)
      }
      await operationGate.leave()
      return snapshot
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @concurrent
  public func shares() async throws -> [InstantShareSnapshot] {
    await operationGate.enter()
    var gateIsHeld = true
    do {
      let userID = try await resolvedAuthenticatedUserID(operation: "list shares", noun: "Share")
      if let contract = configuration.liveShareContract {
        await operationGate.leave()
        gateIsHeld = false
        return try contract.snapshots(
          appID: configuration.appID,
          roots: try await query(contract.queryPlan)
        )
      }
      let snapshots = try await persistence.loadShareSnapshots(
        appID: configuration.appID,
        userID: userID
      )
      await operationGate.leave()
      return snapshots
    } catch {
      if gateIsHeld { await operationGate.leave() }
      throw error
    }
  }

  @concurrent
  public func observeShares() async throws -> AsyncStream<[InstantShareSnapshot]> {
    await operationGate.enter()
    var gateIsHeld = true
    do {
      let userID = try await resolvedAuthenticatedUserID(operation: "observe shares", noun: "Share")
      if let contract = configuration.liveShareContract {
        await operationGate.leave()
        gateIsHeld = false
        let emissions = await observe(contract.queryPlan)
        return liveShareObservation(contract: contract, emissions: emissions)
      }
      let snapshots = try await persistence.loadShareSnapshots(
        appID: configuration.appID,
        userID: userID
      )
      let stream = await sharesObservers.observe(
        key: sharesObservationKey(userID: userID),
        current: snapshots
      )
      await operationGate.leave()
      return stream
    } catch {
      if gateIsHeld { await operationGate.leave() }
      throw error
    }
  }

  private func liveShareObservation(
    contract: InstantLiveShareContract,
    emissions: AsyncStream<InstantQueryEmission>
  ) -> AsyncStream<[InstantShareSnapshot]> {
    contract.observe(
      appID: configuration.appID,
      emissions: emissions
    ) { [weak self] error in
      self?.recordLiveOperationFailure(
        error,
        category: "share",
        event: "share-observation.failed",
        message: "A live Instant share observation failed."
      )
    }
  }

  @concurrent
  public func updateShareMembershipRole(
    shareID rawShareID: String,
    userID rawTargetUserID: String,
    role: InstantShareRole
  ) async throws -> InstantShareSnapshot {
    let shareID = try validatedNonEmpty(
      rawShareID,
      label: "Share id",
      operation: "update share role",
      recovery: "Pass a share id from 'instant-swift-data shares list'."
    )
    let targetUserID = try validatedNonEmpty(
      rawTargetUserID,
      label: "Share member user id",
      operation: "update share role",
      recovery: "Pass the user id of an accepted share member."
    )
    guard role != .owner else {
      throw validationFailed(
        operation: "update share role",
        localID: shareID,
        message: "The owner role cannot be assigned through membership role updates.",
        recovery: "Create a new share as the intended owner, or assign reader/writer to members."
      )
    }

    await operationGate.enter()
    do {
      let userID = try await resolvedAuthenticatedUserID(operation: "update share role", noun: "Share")
      guard let snapshot = try await persistence.loadShareSnapshot(
        appID: configuration.appID,
        shareID: shareID
      ), !snapshot.share.isRevoked else {
        throw shareNotFound(operation: "update share role", localID: shareID)
      }
      guard snapshot.share.ownerUserID == userID else {
        throw shareRolePermissionRejected(snapshot: snapshot, userID: userID)
      }
      guard snapshot.share.ownerUserID != targetUserID else {
        throw validationFailed(
          operation: "update share role",
          localID: targetUserID,
          message: "The share owner's membership role cannot be changed.",
          recovery: "Update reader/writer roles for accepted non-owner members."
        )
      }
      guard snapshot.memberships.contains(where: { membership in
        membership.userID == targetUserID && !membership.isRevoked
      }) else {
        throw shareMembershipNotFound(
          operation: "update share role",
          shareID: shareID,
          userID: targetUserID
        )
      }
      guard let updated = try await persistence.updateShareMembershipRole(
        appID: configuration.appID,
        shareID: shareID,
        userID: targetUserID,
        role: role,
        updatedAt: configuration.now()
      ) else {
        throw shareMembershipNotFound(
          operation: "update share role",
          shareID: shareID,
          userID: targetUserID
        )
      }
      for membership in updated.memberships where !membership.isRevoked {
        try await publishShares(for: membership.userID)
      }
      await operationGate.leave()
      return updated
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @concurrent
  public func revokeShare(id rawShareID: String) async throws -> InstantShareSnapshot {
    let shareID = try validatedNonEmpty(
      rawShareID,
      label: "Share id",
      operation: "revoke share",
      recovery: "Pass a share id from 'instant-swift-data shares list'."
    )

    await operationGate.enter()
    do {
      let userID = try await resolvedAuthenticatedUserID(operation: "revoke share", noun: "Share")
      guard let snapshot = try await persistence.loadShareSnapshot(
        appID: configuration.appID,
        shareID: shareID
      ) else {
        throw shareNotFound(operation: "revoke share", localID: shareID)
      }
      guard snapshot.share.ownerUserID == userID else {
        throw sharePermissionRejected(snapshot: snapshot, userID: userID)
      }
      let revoked = try await persistence.revokeShare(
        appID: configuration.appID,
        shareID: shareID,
        revokedAt: configuration.now()
      ) ?? snapshot
      for membership in revoked.memberships {
        try await publishShares(for: membership.userID)
      }
      await operationGate.leave()
      return revoked
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  private func authorizeSharedRootWrites(
    transaction: InstantStoreTransaction,
    snapshot: InstantStoreSnapshot
  ) async throws {
    let targets = sharedRootWriteTargets(in: transaction, snapshot: snapshot)
    guard !targets.isEmpty else { return }

    for target in targets.sorted(by: sharedRootWriteTargetSort) {
      let snapshots = try await persistence.loadActiveShareSnapshots(
        appID: configuration.appID,
        rootNamespace: target.namespace,
        rootID: target.id
      )
      guard !snapshots.isEmpty else { continue }

      guard let session = try await persistence.loadAuthSession(key: authSessionKey) else {
        throw sharedRootWritePermissionRejected(snapshot: snapshots[0], userID: nil)
      }

      if target.namespace != nil {
        guard canWriteSharedRoot(snapshots, userID: session.userID) else {
          throw sharedRootWritePermissionRejected(
            snapshot: snapshots[0],
            userID: session.userID
          )
        }
      } else {
        let snapshotsByNamespace = Dictionary(grouping: snapshots, by: \.share.rootNamespace)
        for namespace in snapshotsByNamespace.keys.sorted() {
          let namespaceSnapshots = snapshotsByNamespace[namespace] ?? []
          guard canWriteSharedRoot(namespaceSnapshots, userID: session.userID) else {
            throw sharedRootWritePermissionRejected(
              snapshot: namespaceSnapshots[0],
              userID: session.userID
            )
          }
        }
      }
    }
  }

  private func sharedRootWriteTargets(
    in transaction: InstantStoreTransaction,
    snapshot: InstantStoreSnapshot
  ) -> Set<InstantSharedRootWriteTarget> {
    let attributesByID = Dictionary(
      snapshot.attributes.map { ($0.id, $0) },
      uniquingKeysWith: { lhs, _ in lhs }
    )
    var targets: Set<InstantSharedRootWriteTarget> = []

    for operation in transaction.operations {
      switch operation {
      case let .insert(triple), let .merge(triple), let .retract(triple):
        let attribute = attributesByID[triple.attributeID]
        let namespace = sharedRootNamespace(for: triple.attributeID, attribute: attribute)
        targets.insert(InstantSharedRootWriteTarget(namespace: namespace, id: triple.entityID))
        insertRefWriteTargets(
          for: triple.value,
          attribute: attribute,
          snapshot: snapshot,
          attributesByID: attributesByID,
          into: &targets
        )

      case let .insertByLookup(lookup, attributeID, value, _, _),
        let .mergeByLookup(lookup, attributeID, value, _, _),
        let .retractByLookup(lookup, attributeID, value, _, _):
        let attribute = attributesByID[attributeID]
        insertRefWriteTargets(
          for: value,
          attribute: attribute,
          snapshot: snapshot,
          attributesByID: attributesByID,
          into: &targets
        )
        let sourceIDs = entityIDs(
          matching: lookup,
          snapshot: snapshot,
          attributesByID: attributesByID
        )
        if sourceIDs.isEmpty, let target = primaryKeyLookupWriteTarget(
          lookup,
          attributesByID: attributesByID
        ) {
          targets.insert(target)
        }
        guard !sourceIDs.isEmpty else { continue }
        let namespace = sharedRootNamespace(for: attributeID, attribute: attribute)
        for entityID in sourceIDs {
          targets.insert(InstantSharedRootWriteTarget(namespace: namespace, id: entityID))
        }

      case let .deleteEntity(entityID):
        targets.formUnion(
          cascadeDeleteWriteTargets(
            entityID: entityID,
            namespace: nil,
            snapshot: snapshot,
            attributesByID: attributesByID
          )
        )

      case let .deleteEntityInNamespace(entityID, namespace):
        targets.formUnion(
          cascadeDeleteWriteTargets(
            entityID: entityID,
            namespace: namespace,
            snapshot: snapshot,
            attributesByID: attributesByID
          )
        )

      case let .deleteEntityByLookup(lookup):
        let lookupAttribute = lookupAttribute(for: lookup.attributeID, attributesByID: attributesByID)
        let lookupNamespace = lookupAttribute?.namespace
        let entityIDs = entityIDs(
          matching: lookup,
          snapshot: snapshot,
          attributesByID: attributesByID
        )
        if entityIDs.isEmpty, let target = primaryKeyLookupWriteTarget(
          lookup,
          attributesByID: attributesByID
        ) {
          targets.formUnion(
            cascadeDeleteWriteTargets(
              entityID: target.id,
              namespace: target.namespace,
              snapshot: snapshot,
              attributesByID: attributesByID
            )
          )
          targets.insert(target)
        } else {
          for entityID in entityIDs {
            targets.formUnion(
              cascadeDeleteWriteTargets(
                entityID: entityID,
                namespace: lookupNamespace,
                snapshot: snapshot,
                attributesByID: attributesByID
              )
            )
          }
        }

      case .requireEntityMissing, .requireEntityMissingByLookup, .requireEntityExists,
        .requireEntityExistsByLookup, .requireTripleExists, .ruleParams, .ruleParamsByLookup:
        break
      }
    }

    return targets
  }

  private func primaryKeyLookupWriteTarget(
    _ lookup: InstantLookupRef,
    attributesByID: [String: InstantAttribute]
  ) -> InstantSharedRootWriteTarget? {
    let attribute = attributesByID[lookup.attributeID]
    let isPrimaryKey = attribute?.primaryKey == true
      || attribute?.name == "id"
      || lookup.attributeID.hasSuffix("/id")
    guard isPrimaryKey, case let .string(entityID) = lookup.value else { return nil }
    return InstantSharedRootWriteTarget(
      namespace: sharedRootNamespace(for: lookup.attributeID, attribute: attribute),
      id: entityID
    )
  }

  private func sharedRootNamespace(
    for attributeID: String,
    attribute: InstantAttribute?
  ) -> String? {
    if let attribute {
      return attribute.namespace
    }
    let parts = attributeID.split(separator: "/", maxSplits: 1, omittingEmptySubsequences: false)
    guard parts.count == 2, !parts[0].isEmpty else { return nil }
    return String(parts[0])
  }

  private func insertRefWriteTargets(
    for value: InstantValue,
    attribute: InstantAttribute?,
    snapshot: InstantStoreSnapshot,
    attributesByID: [String: InstantAttribute],
    into targets: inout Set<InstantSharedRootWriteTarget>
  ) {
    let targetNamespace: String?
    if let attribute {
      guard attribute.valueType == .ref else { return }
      targetNamespace = attribute.linkNamespace
    } else {
      targetNamespace = nil
    }

    switch value {
    case let .ref(entityID):
      targets.insert(InstantSharedRootWriteTarget(namespace: targetNamespace, id: entityID))

    case let .lookupRef(lookup):
      let entityIDs = entityIDs(
        matching: lookup,
        snapshot: snapshot,
        attributesByID: attributesByID
      )
      if entityIDs.isEmpty, let target = primaryKeyLookupWriteTarget(
        lookup,
        attributesByID: attributesByID
      ) {
        targets.insert(
          InstantSharedRootWriteTarget(
            namespace: targetNamespace ?? target.namespace,
            id: target.id
          )
        )
      }
      for entityID in entityIDs {
        targets.insert(InstantSharedRootWriteTarget(namespace: targetNamespace, id: entityID))
      }

    case .null, .bool, .number, .string, .date, .json:
      break
    }
  }

  private struct RuntimeLookupAttribute {
    var attribute: InstantAttribute
    var isReverse: Bool
    var namespace: String
  }

  private func lookupAttribute(
    for attributeID: String,
    attributesByID: [String: InstantAttribute]
  ) -> RuntimeLookupAttribute? {
    if let attribute = attributesByID[attributeID] {
      return RuntimeLookupAttribute(
        attribute: attribute,
        isReverse: false,
        namespace: attribute.namespace
      )
    }
    guard let attribute = attributesByID.values.first(where: { $0.reverseIdentity == attributeID })
    else {
      return nil
    }
    return RuntimeLookupAttribute(
      attribute: attribute,
      isReverse: true,
      namespace: attribute.linkNamespace
        ?? sharedRootNamespace(for: attributeID, attribute: nil)
        ?? attribute.namespace
    )
  }

  private func cascadeDeleteWriteTargets(
    entityID: String,
    namespace: String?,
    snapshot: InstantStoreSnapshot,
    attributesByID: [String: InstantAttribute],
    visited: Set<InstantSharedRootWriteTarget> = []
  ) -> Set<InstantSharedRootWriteTarget> {
    let visit = InstantSharedRootWriteTarget(namespace: namespace, id: entityID)
    guard !visited.contains(visit) else { return [] }
    var visited = visited
    visited.insert(visit)
    var targets: Set<InstantSharedRootWriteTarget> = [
      visit
    ]

    let outgoingTriples = snapshot.triples.filter { triple in
      guard triple.entityID == entityID else { return false }
      guard let namespace else { return true }
      return attributesByID[triple.attributeID]?.namespace == namespace
    }
    let incomingTriples = snapshot.triples.filter { triple in
      guard let attribute = attributesByID[triple.attributeID],
        attribute.valueType == .ref,
        case let .ref(targetID) = triple.value
      else {
        return false
      }
      guard targetID == entityID else { return false }
      guard let namespace else { return true }
      return attribute.linkNamespace == namespace
    }

    for triple in outgoingTriples {
      guard let attribute = attributesByID[triple.attributeID],
        attribute.valueType == .ref,
        case let .ref(targetID) = triple.value
      else {
        continue
      }
      targets.insert(InstantSharedRootWriteTarget(namespace: attribute.linkNamespace, id: targetID))
      if attribute.onDeleteReverse == .cascade {
        targets.formUnion(
          cascadeDeleteWriteTargets(
            entityID: targetID,
            namespace: attribute.linkNamespace,
            snapshot: snapshot,
            attributesByID: attributesByID,
            visited: visited
          )
        )
      }
    }

    for triple in incomingTriples {
      let attribute = attributesByID[triple.attributeID]
      targets.insert(
        InstantSharedRootWriteTarget(namespace: attribute?.namespace, id: triple.entityID)
      )
      if attribute?.onDelete == .cascade {
        targets.formUnion(
          cascadeDeleteWriteTargets(
            entityID: triple.entityID,
            namespace: attribute?.namespace,
            snapshot: snapshot,
            attributesByID: attributesByID,
            visited: visited
          )
        )
      }
    }

    return targets
  }

  private func entityIDs(
    matching lookup: InstantLookupRef,
    snapshot: InstantStoreSnapshot,
    attributesByID: [String: InstantAttribute]
  ) -> [String] {
    guard let lookupAttribute = lookupAttribute(
      for: lookup.attributeID,
      attributesByID: attributesByID
    ) else {
      return entityIDs(
        matchingForwardAttribute: lookup.attributeID,
        value: lookup.value,
        snapshot: snapshot
      )
    }

    if lookupAttribute.isReverse {
      guard case let .ref(sourceID) = lookup.value else { return [] }
      let ids = snapshot.triples.compactMap { triple -> String? in
        guard triple.entityID == sourceID,
          triple.attributeID == lookupAttribute.attribute.id
        else {
          return nil
        }
        return triple.value.refValue
      }
      return Array(Set(ids)).sorted()
    }

    return entityIDs(
      matchingForwardAttribute: lookupAttribute.attribute.id,
      value: lookup.value,
      snapshot: snapshot
    )
  }

  private func entityIDs(
    matchingForwardAttribute attributeID: String,
    value expectedValue: InstantLookupValue,
    snapshot: InstantStoreSnapshot
  ) -> [String] {
    let ids = snapshot.triples.compactMap { triple -> String? in
      guard triple.attributeID == attributeID,
        lookupValue(expectedValue, matches: triple.value)
      else {
        return nil
      }
      return triple.entityID
    }
    return Array(Set(ids)).sorted()
  }

  private func lookupValue(_ lookupValue: InstantLookupValue, matches value: InstantValue) -> Bool {
    switch (lookupValue, value) {
    case (.null, .null):
      return true
    case let (.bool(lhs), .bool(rhs)):
      return lhs == rhs
    case let (.number(lhs), .number(rhs)):
      return lhs == rhs
    case let (.string(lhs), .string(rhs)):
      return lhs == rhs
    case let (.date(lhs), .date(rhs)):
      return lhs == rhs
    case let (.json(lhs), .json(rhs)):
      return lhs == rhs
    case let (.ref(lhs), .ref(rhs)):
      return lhs == rhs
    case (.null, _), (.bool, _), (.number, _), (.string, _), (.date, _), (.json, _), (.ref, _):
      return false
    }
  }

  private func canWriteSharedRoot(
    _ snapshots: [InstantShareSnapshot],
    userID: String
  ) -> Bool {
    snapshots.contains { snapshot in
      snapshot.memberships.contains { membership in
        membership.userID == userID
          && !membership.isRevoked
          && membership.role.canWriteSharedRoot
      }
    }
  }

  private func sharedRootWriteTargetSort(
    _ lhs: InstantSharedRootWriteTarget,
    _ rhs: InstantSharedRootWriteTarget
  ) -> Bool {
    if lhs.id == rhs.id {
      return (lhs.namespace ?? "") < (rhs.namespace ?? "")
    }
    return lhs.id < rhs.id
  }

  @concurrent
  public func pendingMutations() async -> [PendingMutation] {
    await durableOutboxMutations(
      statuses: [.pending]
    ) { [outbox] in await outbox.pending() }
  }

  /// Whether a retained failed mutation is superseded (#445): every slot it set is covered by a later write of this
  /// device that the server accepted, or holds its value in a live-query result the server sent since it was created;
  /// the rule the runtime applies to a refused re-send itself (library-78 item 3, #441), reported slot by slot. Read
  /// only, on the persistence actor.
  @concurrent
  package func failedMutationSupersession(id: String) async throws -> InstantMutationSupersession {
    recordActorHop(.persistence)
    guard let supersession = try await persistence.failedMutationSupersession(id: id) else {
      throw InstantError(
        code: .validationFailed,
        operation: "check whether a failed outbox mutation is superseded",
        localID: id,
        message: "The outbox mutation '\(id)' is not a retained failed mutation.",
        recovery: "List the failed mutations and check one of those."
      )
    }
    return supersession
  }

  /// `failedMutationSupersession` for every retained failed mutation, keyed by mutation id (#445).
  @concurrent
  package func failedMutationSupersessions() async throws -> [String: InstantMutationSupersession] {
    recordActorHop(.persistence)
    return try await persistence.failedMutationSupersessions()
  }

  @concurrent
  public func failedMutations() async -> [PendingMutation] {
    await durableOutboxMutations(
      statuses: [.failed]
    ) { [outbox] in await outbox.all().filter { $0.status == .failed } }
  }

  /// The oldest `limit` retained failed mutations, read from SQLite without the operation gate and without decoding
  /// the rest (#473). `failedMutations()` decodes every failed row under the operation gate. Scribe lists them at
  /// launch; Michael's iPhone store held 309 failed rows, and after a relaunch that read held the gate for 4.1 s.
  @concurrent
  public func failedMutations(limit: Int) async -> [PendingMutation] {
    guard limit > 0 else { return [] }
    do {
      recordActorHop(.persistence)
      return try await persistence.oldestOutboxMutations(statuses: [.failed], limit: limit)
    } catch {
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "outbox",
        event: "outbox.failed-page-failed",
        message: "Could not read the oldest retained failed mutations; using the resident outbox."
      )
      reportIssue("Instant could not read the oldest retained failed mutations: \(error)")
      recordActorHop(.outbox)
      return Array(await outbox.all().filter { $0.status == .failed }.prefix(limit))
    }
  }

  /// The oldest `limit` mutations bootstrap moved aside instead of letting them stop synchronization, in the order they
  /// had in the outbox (#696). Read from SQLite without the operation gate; the library never sends or deletes them.
  @concurrent
  public func quarantinedMutations(limit: Int) async throws -> [InstantQuarantinedMutation] {
    guard limit > 0 else { return [] }
    recordActorHop(.persistence)
    return try await persistence.quarantinedOutboxMutations(limit: limit)
  }

  /// How many mutations bootstrap moved aside (#696).
  @concurrent
  public func quarantinedMutationCount() async throws -> Int {
    recordActorHop(.persistence)
    return try await persistence.quarantinedOutboxMutationCount()
  }

  /// Sends a quarantined mutation again (#696): its transaction becomes a new local write with the same ID, prepared
  /// against the store as it is now, so it gets its own preparation receipt, and the outbox sends it in its order. The
  /// quarantine keeps its row and records that it was sent again. Throws, and keeps the mutation held, when no held
  /// mutation has this ID, its body no longer decodes, or the write fails as any write can.
  @discardableResult
  @concurrent
  public func retryQuarantinedMutation(id: String) async throws -> InstantStoreMutationResult {
    recordActorHop(.persistence)
    guard let held = try await persistence.heldQuarantinedOutboxMutation(id: id) else {
      throw InstantError(
        code: .validationFailed,
        operation: "send a quarantined mutation again",
        localID: id,
        message: "No held quarantined mutation has the id '\(id)'.",
        recovery: "List the quarantined mutations and send one of those."
      )
    }
    guard let mutation = held.mutation else {
      throw InstantError(
        code: .persistenceFailed,
        operation: "send a quarantined mutation again",
        localID: id,
        message: "The quarantined mutation '\(id)' no longer decodes, so it cannot be sent again.",
        recovery: "Export it from the quarantine; its row is kept exactly as it was."
      )
    }
    // #1648: sent again now, so it goes after every write in the outbox; a `now()` passed from here tied with a write
    // made in the same millisecond and could go out before it.
    let result = try await transact(
      mutation.transaction,
      source: "quarantine-send-again"
    )
    recordActorHop(.persistence)
    try await persistence.markQuarantinedOutboxMutationSentAgain(id: id, now: configuration.now())
    return result
  }

  /// Reads from the server what it holds of a held write, and says whether the write landed (#696).
  ///
  /// A held write's effect on this device's cache is unknown, so the verdict rests on the server's rows: one one-shot
  /// read per entity the write set, the answer's own rows, not this device's view of them. It says
  /// ``InstantQuarantinedMutationVerification/Verdict/applied`` only when the server holds every value the write set (or
  /// a newer one a later accepted write of this device set), ``InstantQuarantinedMutationVerification/Verdict/notApplied(_:)``
  /// only when the write's kept row says it never left this device or the server refused it, and otherwise
  /// ``InstantQuarantinedMutationVerification/Verdict/cannotTell(_:)``, with the reason. Nothing is resolved, sent, or
  /// written but the server's answers, which apply like any server result.
  ///
  /// A retained mutation whose local cache effect is unknown but that is still in the outbox (an application on
  /// ``InstantRetainedMutationRecovery/blockSynchronization``, or a row whose overlay is inactive) is held first, whole,
  /// the move launch makes under ``InstantRetainedMutationRecovery/quarantine``. Throws when nothing holds `id` and no
  /// such row has it.
  @concurrent
  public func verifyQuarantinedMutation(id: String) async throws -> InstantQuarantinedMutationVerification {
    let evidence = try await heldMutationEvidenceHoldingIfNeeded(id: id)
    let serverRead = await readServerRows(for: evidence)
    let verification = InstantQuarantinedMutationVerification(
      evidence: evidence,
      serverRead: serverRead,
      verifiedAt: configuration.now()
    )
    InstantDiagnostics.shared.record(
      .info,
      subsystem: "instant-swift-data-core",
      category: "outbox",
      event: "outbox.quarantined-mutation.verified",
      message: "Verified a held write on the server: \(verification.verdict.summary).",
      metadata: ["mutationID": id, "slotCount": String(verification.slots.count)]
    )
    return verification
  }

  /// Completes a held write the server holds (#696): verifies it again, and only when the verdict is
  /// ``InstantQuarantinedMutationVerification/Verdict/applied`` records it completed, with that verification, beside its
  /// kept row. Its lifecycle observers see it accepted, and it is no longer listed as held. Its body is kept as it is.
  /// Throws, and leaves it held, on any other verdict.
  @discardableResult
  @concurrent
  public func completeQuarantinedMutation(id: String) async throws -> InstantQuarantinedMutationVerification {
    try await settleQuarantinedMutation(id: id, as: .completed)
  }

  /// Discards a held write the server does not hold (#696): verifies it again, and only when the verdict is
  /// ``InstantQuarantinedMutationVerification/Verdict/notApplied(_:)`` records it discarded, with that verification, beside
  /// its kept row. Its lifecycle observers see it failed, the library never sends it, and it is no longer listed as held.
  /// Its body is kept as it is, and this device's cache is not rolled back by guesswork: the server's answers to the
  /// verification apply like any server result. Throws, and leaves it held, on any other verdict.
  @discardableResult
  @concurrent
  public func discardQuarantinedMutation(id: String) async throws -> InstantQuarantinedMutationVerification {
    try await settleQuarantinedMutation(id: id, as: .discarded)
  }

  private func settleQuarantinedMutation(
    id: String,
    as settlement: InstantQuarantinedMutationSettlement
  ) async throws -> InstantQuarantinedMutationVerification {
    let verification = try await verifyQuarantinedMutation(id: id)
    guard settlement.isAllowed(by: verification.verdict) else {
      throw InstantError(
        code: .validationFailed,
        operation: settlement.operation,
        localID: id,
        localMutationDisposition: .retainedUnknown,
        message: "Held write '\(id)' stays held: \(verification.verdict.summary).",
        recovery: "Complete a held write only when its verification says applied, and discard one only when it says "
          + "not applied. Verify it again later, send it again, or leave it held; it is kept either way."
      )
    }
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.sortedKeys]
    let evidenceJSON = String(decoding: try encoder.encode(verification), as: UTF8.self)
    recordActorHop(.persistence)
    let resolved = try await persistence.resolveQuarantinedOutboxMutation(
      id: id,
      resolution: settlement.resolution,
      evidenceJSON: evidenceJSON,
      now: configuration.now()
    )
    guard resolved > 0 else {
      throw InstantError(
        code: .validationFailed,
        operation: settlement.operation,
        localID: id,
        message: "Held write '\(id)' was settled or sent again while it was being verified.",
        recovery: "List the quarantined mutations again."
      )
    }
    InstantDiagnostics.shared.record(
      .info,
      subsystem: "instant-swift-data-core",
      category: "outbox",
      event: "outbox.quarantined-mutation.\(settlement.resolution)",
      message: "Settled a held write (\(settlement.resolution)): \(verification.verdict.summary).",
      metadata: ["mutationID": id]
    )
    return verification
  }

  /// The held write's evidence; a retained mutation whose effect is unknown, still in the outbox, is held first (#134).
  private func heldMutationEvidenceHoldingIfNeeded(id: String) async throws -> InstantHeldWriteEvidence {
    recordActorHop(.persistence)
    if let evidence = try await persistence.heldQuarantinedMutationEvidence(id: id) {
      return evidence
    }
    try await enterOperationGateUnlessCancelled(operation: "hold a retained mutation whose local effect is unknown")
    let moved: Bool
    do {
      recordActorHop(.persistence)
      moved = try await persistence.quarantineRetainedUnknownOutboxMutation(id: id, now: configuration.now())
      if moved {
        let state = try await loadStateWithDurableOutboxSynchronizingStore()
        recordActorHop(.outbox)
        await outbox.replace(with: state.snapshot.outbox)
      }
    } catch {
      await leaveOperationGate()
      throw error
    }
    await leaveOperationGate()
    if moved {
      recordActorHop(.persistence)
      if let evidence = try await persistence.heldQuarantinedMutationEvidence(id: id) {
        return evidence
      }
    }
    throw InstantError(
      code: .validationFailed,
      operation: "verify a quarantined mutation",
      localID: id,
      message: "No held write, and no retained mutation whose local cache effect is unknown, has the id '\(id)'.",
      recovery: "List the quarantined mutations and verify one of those."
    )
  }

  /// The server's own rows for every entity a held write set, or why they could not be read (#696).
  private func readServerRows(for evidence: InstantHeldWriteEvidence) async -> InstantServerRowsRead {
    guard let slots = evidence.slots else { return .rows([]) }
    var rows: [InstantTriple] = []
    do {
      for plan in InstantQuarantinedMutationVerification.serverReadPlans(for: slots) {
        rows.append(contentsOf: try await serverRowsOnce(plan))
      }
    } catch {
      return .failed((error as? InstantError)?.message ?? String(describing: error))
    }
    return .rows(rows)
  }

  /// The rows the server's answer to `plan` carried, read from the server now (#696).
  ///
  /// `queryOnce` answers from this device's store once the server's answer is applied, so unsent later writes and a
  /// held write's own leftover effect color what it returns. This returns the answer's own rows, in this device's
  /// attribute IDs: what the server holds. It registers, sends and waits as `queryOnceThroughLive` does (upstream
  /// `Reactor.queryOnce`), and needs the server: with no live transport, or none open and none to open, it throws.
  private func serverRowsOnce(_ plan: InstantQueryPlan) async throws -> [InstantTriple] {
    guard configuration.liveTransport != nil else {
      throw serverRowsUnreadable("This runtime has no live transport, so the server cannot be read.")
    }
    recordActorHop(.liveSession)
    guard await liveSession.isOpen || configuration.autoConnectLiveTransport else {
      throw serverRowsUnreadable("The live connection is not open, so the server cannot be read.")
    }
    let query = try InstantLiveQueryEncoder.encode(plan)
    let registrationKey = try InstantLiveQueryEncoder.registrationKey(for: query)
    let observedRevision = await liveQueryAcknowledgements.revision(for: registrationKey)
    recordActorHop(.liveSession)
    if await liveSession.isAnsweredOnCurrentSocket(key: registrationKey) {
      // A live query of this exact shape is open and answered on this socket: its stored result is the server's rows,
      // kept current by every refresh since.
      recordActorHop(.persistence)
      return try await persistence.liveQueryResult(key: registrationKey)?.triples ?? []
    }
    serverAnswerCaptures.expect(registrationKey)
    defer { serverAnswerCaptures.forget(registrationKey) }
    await liveQueryResultState.retain(key: registrationKey)
    let cleanupOwner = InstantAsyncCancellationOwner(
      cancelAndWait: { [self] in
        await liveQueryResultState.release(key: registrationKey)
        let ended = try? await liveSession.unregisterQuery(
          key: registrationKey,
          clientEventID: configuration.makeID()
        )
        if ended == true {
          await endedOneShotQueries.insert(registrationKey)
          await liveQueryAcknowledgements.forget(key: registrationKey)
        }
      }
    )
    do {
      try Task.checkCancellation()
      await enterOperationGate(priority: .interactive, writes: [])
      let owedSend = await liveSession.recordQueryRegistration(
        query,
        key: registrationKey,
        requiresServerAcknowledgement: true
      )
      await leaveOperationGate()
      if let owedSend {
        do {
          try await liveSession.sendQueryRegistration(owedSend, clientEventID: configuration.makeID())
        } catch is InstantReceiverOwnedLiveSessionSendFailure {
          // The next session's init sends it, as `queryOnceThroughLive` relies on (#1796).
        }
      }
      try await ensureLiveConnectionIfNeeded()
      try await waitForLiveQueryAcknowledgement(key: registrationKey, after: observedRevision)
    } catch {
      cleanupOwner.finish()
      await cleanupOwner.wait()
      throw error
    }
    cleanupOwner.finish()
    await cleanupOwner.wait()
    guard let answer = serverAnswerCaptures.answer(for: registrationKey) else {
      // add-query-exists: the server answered this query on this socket already; its stored result is that answer.
      recordActorHop(.persistence)
      return try await persistence.liveQueryResult(key: registrationKey)?.triples ?? []
    }
    recordActorHop(.store)
    let attributes = await store.attributeStoreSnapshot().attributes
    let translation = try InstantLiveRefreshTranslator.translate(
      InstantLiveRefreshOK(
        clientEventID: nil,
        processedTransactionID: answer.processedTransactionID,
        attrs: answer.serverAttributes,
        computations: [
          .object([
            "instaql-query": query,
            "instaql-result": .array(answer.result),
          ])
        ]
      ),
      existingAttributes: attributes,
      receivedAt: configuration.now()
    )
    return translation.queryResultReplacements.first?.triples ?? []
  }

  private func serverRowsUnreadable(_ message: String) -> InstantError {
    InstantError(
      code: .networkFailed,
      operation: "read the server's rows",
      message: message,
      recovery: "Connect to the server, then verify again."
    )
  }

  /// The oldest `limit` pending mutations, in send order, read from SQLite without the operation gate and without
  /// decoding the rest of the queue (#445). Scribe's Sync view lists pending writes while a recording keeps writing;
  /// `pendingMutations()` decodes every pending row under the operation gate, and on Michael's iPhone after a relaunch
  /// that read held the gate for 4.1 s while the recording's writes waited.
  @concurrent
  public func pendingMutations(limit: Int) async -> [PendingMutation] {
    guard limit > 0 else { return [] }
    do {
      recordActorHop(.persistence)
      return try await persistence.oldestOutboxMutations(statuses: [.pending], limit: limit)
    } catch {
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "outbox",
        event: "outbox.pending-page-failed",
        message: "Could not read the oldest durable pending mutations; using the resident outbox."
      )
      reportIssue("Instant could not read the oldest durable pending mutations: \(error)")
      recordActorHop(.outbox)
      return Array(await outbox.pending().prefix(limit))
    }
  }

  @concurrent
  public func pendingMutationCount() async -> Int {
    do {
      recordActorHop(.persistence)
      return try await persistence.countOutboxMutations(status: .pending)
    } catch {
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "outbox",
        event: "outbox.pending-count-failed",
        message: "Could not count durable pending mutations; using the resident outbox count."
      )
      reportIssue("Instant could not count durable pending mutations: \(error)")
      recordActorHop(.outbox)
      return await outbox.pending().count
    }
  }

  @concurrent
  public func observeMutationLifecycle(
    id rawID: String
  ) async throws -> AsyncStream<InstantMutationLifecycleEvent> {
    let id = try validatedNonEmpty(
      rawID,
      label: "Mutation id",
      operation: "observe mutation lifecycle",
      recovery: "Pass the transaction id used to submit the mutation."
    )
    await enterOperationGate()
    let resolution: InstantMutationLifecycleResolution
    do {
      recordActorHop(.persistence)
      resolution = try await persistence.resolveMutationLifecycle(id: id)
      await leaveOperationGate()
    } catch {
      await leaveOperationGate()
      throw error
    }
    return await mutationLifecycleObservers.observe(
      key: resolution.observationID,
      current: resolution.event
    )
  }

  @concurrent
  public func outboxMutations() async -> [PendingMutation] {
    await durableOutboxMutations(
      statuses: [.pending, .failed]
    ) { [outbox] in await outbox.all().filter { $0.status != .confirmed } }
  }

  /// Every durable outbox row with one of `statuses`, including accepted rows waiting for the watermark.
  @concurrent
  package func durableOutboxMutationsForTesting(
    statuses: [InstantMutationStatus] = [.pending, .confirmed, .failed]
  ) async -> [PendingMutation] {
    await durableOutboxMutations(statuses: statuses) { [] }
  }

  @concurrent
  package func mutationDeliveryBarrierMutations() async -> [PendingMutation] {
    await outbox.all()
  }

  @concurrent
  package func mutationDeliveryBarrierSummary() async throws
    -> InstantMutationDeliveryBarrierSummary
  {
    recordActorHop(.persistence)
    return try await persistence.mutationDeliveryBarrierSummary()
  }

  private func durableOutboxMutations(
    statuses: [InstantMutationStatus],
    fallback: @Sendable () async -> [PendingMutation]
  ) async -> [PendingMutation] {
    await enterOperationGate(priority: .background)
    do {
      for _ in 0..<5 {
        // The state and the rows, checked against its revisions, in one persistence turn (#403).
        let (_, loadedMutations) = try await loadCompactStateSynchronizingStore { persistence, state in
          try persistence.loadOutboxMutations(
            statuses: statuses,
            expectedStoreRevision: state.storeRevision,
            expectedOutboxRevision: state.outboxRevision
          )
        }
        guard let mutations = loadedMutations else { continue }
        await leaveOperationGate()
        return mutations
      }
      throw outboxChangedDuringInspection()
    } catch {
      await leaveOperationGate()
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "outbox",
        event: "outbox.inspection-hydration-failed",
        message: "Could not reconstruct durable outbox mutations for inspection."
      )
      reportIssue(
        "Instant could not reconstruct durable outbox mutations for inspection: \(error)"
      )
      return await fallback()
    }
  }

  func liveMutationReservationCountsForTesting() async -> (
    ids: Int,
    stepCounts: Int,
    deadlines: Int
  ) {
    await liveSession.mutationReservationCountsForTesting()
  }

  @concurrent
  public func outboxTransportMutations(includeFailed: Bool = false) async
    -> [InstantTransportMutation]
  {
    do {
      return try await outboxTransportMutationsForDelivery(includeFailed: includeFailed)
    } catch {
      recordOutboxTransportHydrationFailure(error)
      return []
    }
  }

  private func recordOutboxTransportHydrationFailure(_ error: Error) {
    InstantDiagnostics.shared.record(
      error: error,
      subsystem: "instant-swift-data-core",
      category: "outbox",
      event: "outbox.transport-hydration-failed",
      message: "Could not reconstruct durable outbox transactions for delivery."
    )
    reportIssue(
      """
      Instant could not reconstruct durable outbox transactions for delivery.

      \(String(describing: error))

      The mutations remain durable in SQLite and were not sent. Inspect the local cache, then retry.
      """
    )
  }

  private func recordFailedMutationRetryWindowFailure(_ error: Error) {
    InstantDiagnostics.shared.record(
      error: error,
      subsystem: "instant-swift-data-core",
      category: "outbox",
      event: "outbox.failed-mutation-retry.window-failed",
      message: "Could not transition one bounded failed-mutation retry window."
    )
    reportIssue(
      """
      Instant could not transition one bounded failed-mutation retry window.

      \(String(describing: error))

      The mutations remain durable in SQLite. The healthy delivery pump will retry after a bounded delay.
      """
    )
  }

  private func outboxTransportMutationsForDelivery(includeFailed: Bool = false) async throws
    -> [InstantTransportMutation]
  {
    await enterOperationGate()
    do {
      for _ in 0..<5 {
        recordActorHop(.persistence)
        let state = try await loadCompactStateSynchronizingStore()
        let statuses: [InstantMutationStatus] = includeFailed
          ? [.pending, .confirmed, .failed]
          : [.pending, .confirmed]
        guard let hydrated = try await persistence.loadOutboxMutations(
          statuses: statuses,
          expectedStoreRevision: state.storeRevision,
          expectedOutboxRevision: state.outboxRevision
        ) else { continue }
        // Public inspection is read-only. SQLite remains the queue authority;
        // only the atomic automatic-delivery claim populates the resident
        // rejection/barrier actor.
        let mutations = hydrated
          .filter { mutation in
            switch mutation.status {
            case .pending:
              return true
            case .confirmed:
              return !mutation.provesServerAcceptance
            case .failed:
              return includeFailed
            }
          }
          .sorted(by: PendingMutation.creationOrder)
        // Inspection may omit a row that was quarantined while its optimistic
        // overlay remains locally visible. Without the automatic claim's
        // revision-qualified durable successor proof, visible-state filtering
        // could therefore erase an older write and return neither intent. Raw
        // ordered operations are the conservative truthful projection.
        let transport = mutations.map { mutation in
          var transportMutation = InstantTransportMutation(mutation)
          // A local receipt preserves the existing public `.confirmed` result, but it is still
          // unacknowledged from Instant's perspective and must use the wire-level pending shape.
          if mutation.status == .confirmed, !mutation.provesServerAcceptance {
            transportMutation.status = .pending
          }
          return transportMutation
        }
        await leaveOperationGate()
        return transport
      }
      throw outboxChangedDuringTransportHydration()
    } catch {
      await leaveOperationGate()
      throw error
    }
  }

  /// - Parameter probesOneWrite: Claim at most one write in flight, while the server has answered a write with a
  ///   transient error and has not accepted one since (#376).
  /// - Parameter keepsLateClaims: Keep this runtime's claims that passed their deadline, for a session that still
  ///   delivers frames (#1942).
  private func automaticOutboxTransportMutationsForDelivery(
    probesOneWrite: Bool = false,
    keepsLateClaims: (keep: InstantLateClaimKeep, quietMilliseconds: Int64)? = nil
  ) async throws -> InstantAutomaticOutboxTransportSelection {
    try await enterOperationGateUnlessCancelled(
      operation: "claim automatic outbox transport mutations for delivery",
      writes: []
    )
    do {
      // #653: windows writes' saves claimed before this pass took the gate go out before anything it claims now.
      recordActorHop(.deliveryPump)
      let claimedAtSave = await mutationDeliveryPump.takeClaimedAtSave()
      let now = configuration.now()
      recordActorHop(.persistence)
      let window = try await persistence.claimAutomaticOutboxDeliveryWindow(
        InstantAutomaticOutboxClaimRequest(
          claimantID: automaticDeliveryClaimantID,
          claimToken: UUID().uuidString.lowercased(),
          now: now,
          maximumMutationCount: probesOneWrite
            ? 1
            : InstantAutomaticOutboxClaimLimits.maximumMutationCount,
          // A launch that ended left these claims; nothing can answer them, so they go out again now (#990).
          claimantHasEnded: { [process = configuration.outboxClaimantProcess] claimantID in
            process.hasEnded(claimantID: claimantID)
          },
          keepsLateClaims: keepsLateClaims?.keep
        )
      )
      if let keepsLateClaims, !window.keptLateMutationIDs.isEmpty || !window.givenUpLateMutationIDs.isEmpty {
        await noteLateClaims(window, keep: keepsLateClaims, now: now)
      }
      recordActorHop(.outbox)
      for mutation in window.supersededMutations {
        await publishMutationLifecycle(mutation)
        await outbox.remove(id: mutation.id)
        await liveSession.forgetEarlierOffers(of: mutation.id)
      }
      for mutation in window.failedMutations {
        await publishMutationLifecycle(mutation)
        await outbox.remove(id: mutation.id)
      }
      for mutation in window.mutations {
        await outbox.replace(mutation)
      }
      if !window.failedMutations.isEmpty || !window.supersededMutations.isEmpty {
        _ = try? await publishConnectionStatusWithGateHeld()
      }
      let mutations = InstantBoundedOutboxDelivery.transportMutations(in: window)
      await leaveOperationGate()
      return InstantAutomaticOutboxTransportSelection(
        mutations: mutations,
        claimToken: window.claimToken,
        claimedMutationIDs: Set(window.mutations.map(\.id)),
        reclaimedMutationIDs: window.reclaimedMutationIDs,
        nextClaimDeadlineMilliseconds: window.nextClaimDeadlineMilliseconds,
        shouldContinueImmediately: window.shouldContinueImmediately,
        claimedAtSaveBefore: claimedAtSave
      )
    } catch {
      await leaveOperationGate()
      throw error
    }
  }

  @concurrent
  public func flushPendingMutations(limit: Int? = nil) async throws
    -> InstantMutationTransportFlushResult
  {
    if let limit, limit < 0 {
      throw validationFailed(
        operation: "flush outbox",
        message: "Flush limit must be greater than or equal to 0.",
        recovery:
          "Pass a non-negative --limit value, or omit --limit to flush one fixed bounded delivery window."
      )
    }
    if limit == 0 {
      return try await emptyExplicitMutationFlushResult()
    }

    try await enterMutationFlushGateUnlessCancelled()
    recordActorHop(.task)
    guard let handle = explicitMutationFlushOwner.start({ [self] ownerToken in
      try await performBoundedExplicitMutationFlush(
        limit: limit,
        ownerToken: ownerToken
      )
    }) else {
      await leaveMutationFlushGate()
      throw InstantError(
        code: .networkFailed,
        operation: "flush outbox",
        message: "Cannot begin an explicit flush while Instant is closing or closed.",
        recovery: "Call connect() before flushing one bounded pending-mutation window."
      )
    }
    let completion = await withTaskCancellationHandler {
      await handle.completion()
    } onCancel: {
      self.explicitMutationFlushOwner.cancel(handle)
    }
    await leaveMutationFlushGate()
    guard let completion else { throw CancellationError() }
    switch completion {
    case let .success(result):
      return result
    case let .failure(error):
      throw error
    case .cancelled:
      throw CancellationError()
    }
  }

  private func emptyExplicitMutationFlushResult() async throws
    -> InstantMutationTransportFlushResult
  {
    try await enterOperationGateUnlessCancelled(operation: "read empty explicit flush result")
    do {
      recordActorHop(.persistence)
      let pendingMutationCount = try await persistence.countOutboxMutations(status: .pending)
      let mutationCount = try await persistence.countOutboxMutations()
      await leaveOperationGate()
      return InstantMutationTransportFlushResult(
        request: InstantMutationTransportRequest(
          appID: configuration.appID,
          apiURI: configuration.apiURI,
          websocketURI: configuration.websocketURI,
          mutations: []
        ),
        results: [],
        confirmed: [],
        failed: [],
        pendingMutationCount: pendingMutationCount,
        mutationCount: mutationCount
      )
    } catch {
      await leaveOperationGate()
      throw error
    }
  }

  private func performBoundedExplicitMutationFlush(
    limit: Int?,
    ownerToken: UInt64
  ) async throws -> InstantMutationTransportFlushResult {
    let flushClaimToken = UUID().uuidString.lowercased()
    let flushClaimantID = "\(automaticDeliveryClaimantID)-explicit-\(flushClaimToken)"
    let request: InstantMutationTransportRequest
    let selectedMutations: [PendingMutation]
    let selectedMutationIDs: Set<String>
    let selectionFailures: [PendingMutation]
    let selectionDecodedBodyByteCount: Int
    let pendingCountAfterSelection: Int
    let mutationCountAfterSelection: Int

    try await enterOperationGateUnlessCancelled(operation: "select bounded explicit outbox flush")
    do {
      // The claim, the stored connection state, and both counts in one persistence turn (#403). Nothing between them
      // reads or writes SQLite. Each read after the claim keeps its outcome, so a failure still surfaces where its
      // await did: after the reservations are released and the resident outbox is refreshed.
      let claimNow = configuration.now()
      let connectionStateKey = connectionStateMetadataKey
      let selection = try await withPersistence { persistence in
        let window = try persistence.claimExplicitOutboxDeliveryWindow(
          limit: limit,
          claimantID: flushClaimantID,
          claimToken: flushClaimToken,
          now: claimNow
        )
        let connectionState: Result<InstantConnectionState, any Error>
        do {
          connectionState = .success(
            try persistence.loadMetadataValue(key: connectionStateKey)
              .flatMap(InstantConnectionState.init(rawValue:))
              ?? .opened
          )
        } catch {
          connectionState = .failure(error)
        }
        let counts: Result<(pending: Int, all: Int), any Error>
        do {
          counts = .success((
            pending: try persistence.countOutboxMutations(status: .pending),
            all: try persistence.countOutboxMutations()
          ))
        } catch {
          counts = .failure(error)
        }
        return (window: window, connectionState: connectionState, counts: counts)
      }
      let window = selection.window
      // `releaseMutationReservations` returns at once for an empty set; skip the hop then.
      if !window.reclaimedMutationIDs.isEmpty {
        recordActorHop(.liveSession)
        await liveSession.releaseMutationReservations(
          window.reclaimedMutationIDs,
          timedOut: true
        )
      }
      selectedMutations = window.mutations
      selectedMutationIDs = Set(window.mutations.map(\.id))
      selectionFailures = window.failedMutations
      selectionDecodedBodyByteCount = window.decodedBodyByteCount
      request = InstantMutationTransportRequest(
        appID: configuration.appID,
        apiURI: configuration.apiURI,
        websocketURI: configuration.websocketURI,
        mutations: InstantBoundedOutboxDelivery.transportMutations(in: window)
      )
      for mutation in window.failedMutations {
        await publishMutationLifecycle(mutation)
        recordActorHop(.outbox)
        await outbox.remove(id: mutation.id)
      }
      if !window.mutations.isEmpty {
        recordActorHop(.outbox)
        await outbox.replace(contentsOf: window.mutations)
      }
      if !window.failedMutations.isEmpty {
        _ = try? await publishConnectionStatusWithGateHeld()
      }
      if !window.mutations.isEmpty,
        try selection.connectionState.get() == .closed
      {
        recordActorHop(.persistence)
        _ = try await persistence.releaseAutomaticOutboxClaim(token: flushClaimToken)
        throw InstantError(
          code: .networkFailed,
          operation: "flush outbox",
          message:
            "Cannot flush \(window.mutations.count) pending mutation(s) while the Instant connection is closed.",
          recovery: "Call connect() before flushing pending mutations."
        )
      }
      let countsAfterSelection = try selection.counts.get()
      pendingCountAfterSelection = countsAfterSelection.pending
      mutationCountAfterSelection = countsAfterSelection.all
      await leaveOperationGate()
    } catch {
      await leaveOperationGate()
      throw error
    }

    if Task.isCancelled {
      if !selectedMutations.isEmpty {
        let release = Task { [self] in
          recordActorHop(.persistence)
          _ = try? await persistence.releaseAutomaticOutboxClaim(token: flushClaimToken)
        }
        await release.value
      }
      throw CancellationError()
    }

    guard !selectedMutations.isEmpty else {
      return InstantMutationTransportFlushResult(
        request: request,
        results: [],
        confirmed: [],
        failed: selectionFailures,
        pendingMutationCount: pendingCountAfterSelection,
        mutationCount: mutationCountAfterSelection
      )
    }

    let race = InstantExplicitMutationTransportRace()
    let transportOperation = configuration.mutationTransport.prepareOperation(request)
    let operationCancellation = InstantExplicitMutationOperationCancellation(
      operation: transportOperation,
      race: race
    )
    explicitMutationFlushOwner.installCancellation(token: ownerToken) {
      operationCancellation.cancel()
    }
    if Task.isCancelled {
      operationCancellation.cancel()
      let release = Task { [self] in
        recordActorHop(.persistence)
        _ = try? await persistence.releaseAutomaticOutboxClaim(token: flushClaimToken)
      }
      await release.value
      throw CancellationError()
    }
    recordActorHop(.mutationTransport)
    let transportTask = Task { () -> InstantExplicitMutationTransportOutcome in
      let outcome: InstantExplicitMutationTransportOutcome
      do {
        outcome = .response(try await transportOperation.run())
      } catch is CancellationError {
        outcome = .cancelled
      } catch let error as InstantError {
        outcome = .failure(error)
      } catch {
        outcome = .failure(InstantError(
          code: .networkFailed,
          operation: "flush Instant mutation transport",
          message: String(describing: error),
          recovery: "Inspect the configured mutation transport and retry the bounded durable outbox window."
        ))
      }
      race.resolve(.completed)
      return outcome
    }
    operationCancellation.installTransportTask(transportTask)
    let deadlineSleep = configuration.explicitMutationTransportDeadlineSleep
    recordActorHop(.task)
    let deadlineTask = Task {
      do {
        try await deadlineSleep(
          UInt64(InstantOutboxClaimLimits.claimTimeoutMilliseconds)
        )
        try Task.checkCancellation()
        transportOperation.abort()
        transportTask.cancel()
        race.resolve(.timedOut)
      } catch {}
    }
    operationCancellation.installDeadlineTask(deadlineTask)
    let renewalSleep = configuration.explicitMutationClaimRenewalSleep
    recordActorHop(.task)
    let renewalTask = Task { [self] in
      while true {
        do {
          try await renewalSleep(1_000)
          try Task.checkCancellation()
          recordActorHop(.persistence)
          let renewed = try await persistence.renewOutboxClaim(
            token: flushClaimToken,
            claimantID: flushClaimantID,
            deadlineMilliseconds: configuration.now().milliseconds
              + InstantOutboxClaimLimits.claimTimeoutMilliseconds
          )
          guard renewed else {
            throw InstantError(
              code: .networkFailed,
              operation: "renew explicit outbox claim",
              message: "The exact explicit-flush claim was lost before transport disposition.",
              recovery: "Do not resend this window until its durable mutation state is inspected."
            )
          }
        } catch is CancellationError {
          return
        } catch let error as InstantError {
          transportOperation.abort()
          transportTask.cancel()
          deadlineTask.cancel()
          race.resolve(.renewalFailed(error))
          return
        } catch {
          let failure = InstantError(
            code: .persistenceFailed,
            operation: "renew explicit outbox claim",
            message: String(describing: error),
            recovery: "Inspect the durable outbox claim before retrying this bounded window."
          )
          transportOperation.abort()
          transportTask.cancel()
          deadlineTask.cancel()
          race.resolve(.renewalFailed(failure))
          return
        }
      }
    }
    let event = await race.firstEvent()
    let terminalError: InstantError?
    let returnsCancellation: Bool
    let cleanupPhase: String?
    switch event {
    case .completed:
      terminalError = nil
      returnsCancellation = false
      cleanupPhase = "response-disposition"
      deadlineTask.cancel()
    case .timedOut:
      terminalError = InstantError(
        code: .networkFailed,
        operation: "flush Instant mutation transport",
        message: "Timed out after 5000ms waiting for the configured Instant mutation transport.",
        recovery:
          "Instant aborted the transport and kept the exact durable claim renewed while awaiting final response disposition."
      )
      returnsCancellation = false
      cleanupPhase = "deadline"
    case .cancelled:
      terminalError = nil
      returnsCancellation = true
      cleanupPhase = "cancellation-or-close"
    case let .renewalFailed(error):
      terminalError = error
      returnsCancellation = false
      cleanupPhase = "claim-renewal"
    }

    let cleanupWatchdog: Task<Void, Never>? = cleanupPhase.map { phase in
      let sleep = configuration.explicitMutationCleanupWatchdogSleep
      recordActorHop(.task)
      return Task { [weak self] in
        do {
          try await sleep(5_000)
          try Task.checkCancellation()
        } catch {
          return
        }
        guard let self else { return }
        InstantDiagnostics.shared.record(
          .warning,
          subsystem: "instant-swift-data-core",
          category: "outbox",
          event: "outbox.explicit-flush.cleanup-stalled",
          message:
            "Instant has waited another 5 seconds for exact explicit-flush cleanup and will continue waiting.",
          metadata: [
            "appID": self.configuration.appID,
            "phase": phase,
            "claimToken": flushClaimToken,
            "selectedMutationCount": String(selectedMutations.count),
            "decodedBodyByteCount": String(selectionDecodedBodyByteCount),
          ]
        )
      }
    }

    let outcome = await transportTask.value
    recordActorHop(.task)
    let disposition = Task { [self] () -> InstantExplicitMutationDisposition in
      switch outcome {
      case let .response(response):
        do {
          return .success(try await applyExplicitMutationTransportResponse(
            request: request,
            response: response,
            selectedMutations: selectedMutations,
            selectedMutationIDs: selectedMutationIDs,
            selectionFailures: selectionFailures,
            claimToken: flushClaimToken
          ))
        } catch let error as InstantError {
          return .responseFailure(error)
        } catch {
          return .responseFailure(InstantError(
            code: .persistenceFailed,
            operation: "apply explicit mutation transport response",
            message: String(describing: error),
            recovery: "Inspect the exact durable outbox claim before retrying."
          ))
        }
      case let .failure(error):
        recordActorHop(.persistence)
        _ = try? await persistence.releaseAutomaticOutboxClaim(token: flushClaimToken)
        await recordMutationTransportFailure(error)
        return .transportFailure(error)
      case .cancelled:
        recordActorHop(.persistence)
        _ = try? await persistence.releaseAutomaticOutboxClaim(token: flushClaimToken)
        return .transportCancelled
      }
    }
    let dispositionResult = await disposition.value
    renewalTask.cancel()
    deadlineTask.cancel()
    _ = await (renewalTask.value, deadlineTask.value)
    cleanupWatchdog?.cancel()
    await cleanupWatchdog?.value

    if case let .responseFailure(error) = dispositionResult {
      throw error
    }
    if let terminalError {
      await recordMutationTransportFailure(terminalError)
      throw terminalError
    }
    if returnsCancellation || Task.isCancelled {
      throw CancellationError()
    }
    switch dispositionResult {
    case let .success(result):
      return result
    case let .transportFailure(error):
      throw error
    case .transportCancelled:
      throw InstantError(
        code: .networkFailed,
        operation: "flush Instant mutation transport",
        message: "The configured mutation transport ended through cancellation.",
        recovery: "Retry the bounded durable outbox window when the transport is available."
      )
    case .responseFailure:
      fatalError("The explicit response-disposition failure was handled above.")
    }
  }

  private func applyExplicitMutationTransportResponse(
    request: InstantMutationTransportRequest,
    response: InstantMutationTransportResponse,
    selectedMutations: [PendingMutation],
    selectedMutationIDs: Set<String>,
    selectionFailures: [PendingMutation],
    claimToken: String
  ) async throws -> InstantMutationTransportFlushResult {
    guard response.results.count <= InstantOutboxClaimLimits.maximumMutationCount else {
      recordActorHop(.persistence)
      _ = try? await persistence.releaseAutomaticOutboxClaim(token: claimToken)
      throw InstantError(
        code: .validationFailed,
        operation: "apply explicit mutation transport response",
        message:
          "The mutation transport returned more results than one bounded delivery window permits.",
        recovery:
          "Return at most \(InstantOutboxClaimLimits.maximumMutationCount) results and only one outcome per mutation id."
      )
    }
    var resultByMutationID: [String: InstantMutationTransportResult] = [:]
    resultByMutationID.reserveCapacity(selectedMutationIDs.count)
    for result in response.results where selectedMutationIDs.contains(result.mutationID) {
      if let existing = resultByMutationID[result.mutationID] {
        guard existing == result else {
          recordActorHop(.persistence)
          _ = try? await persistence.releaseAutomaticOutboxClaim(token: claimToken)
          throw InstantError(
            code: .validationFailed,
            operation: "apply explicit mutation transport response",
            localID: result.mutationID,
            message:
              "The mutation transport returned conflicting terminal results for one bounded-window mutation.",
            recovery:
              "Fix the transport to return at most one outcome per mutation id before retrying."
          )
        }
      } else {
        resultByMutationID[result.mutationID] = result
      }
    }
    let results = selectedMutations.compactMap { resultByMutationID[$0.id] }
    // A transport may return several terminal results for one claimed window. Reject each row
    // through the row-addressed component path before confirming successors, so no accepted
    // optimistic layer disappears before a rejected predecessor is peeled and replayed.
    var terminalFailures = selectionFailures
    do {
      for result in results where result.outcome == .failed {
        let message =
          result.message ?? "The Instant mutation transport rejected the mutation."
        if let failed = try await failClaimedMutation(
            id: result.mutationID,
            failure: InstantMutationFailure(
              code: PendingMutation.failureCode(message: message),
              message: message
            ),
            requiredClaimToken: claimToken,
            recordsConnectionFailure: true
          )
        {
          terminalFailures.append(failed)
        }
      }
    } catch {
      recordActorHop(.persistence)
      _ = try? await persistence.releaseAutomaticOutboxClaim(token: claimToken)
      throw error
    }

    await enterOperationGate()
    do {
      let confirmationResults = results.filter { $0.outcome == .confirmed }
      recordActorHop(.persistence)
      let confirmedMutations = try await persistence.confirmExplicitlyFlushedOutboxMutations(
        confirmationResults,
        selectedMutations: selectedMutations,
        claimToken: claimToken
      )
      if !confirmedMutations.isEmpty {
        recordActorHop(.outbox)
        await outbox.remove(ids: Set(confirmedMutations.map(\.id)))
      }
      for mutation in confirmedMutations {
        await publishMutationLifecycle(mutation)
      }

      // What follows the confirmation, in one persistence turn and in the order of its former awaits (#403): the
      // failed count, the opened state when nothing failed, the connection status, the claim's release, and the
      // counts. The status publishes before a failed release or count throws, as it did one await at a time.
      let keys = connectionStatusKeys
      let now = configuration.now()
      let hasTerminalFailures = !terminalFailures.isEmpty
      // #1132: the turn may write the opened state; it publishes the status it read after, if it could read one.
      forgetConnectionStatusInputs()
      let settled = try await withPersistence { persistence in
        let remainingFailedMutationCount = try persistence.countOutboxMutations(status: .failed)
        if !hasTerminalFailures, remainingFailedMutationCount == 0 {
          let storedState = try persistence.loadMetadataValue(key: keys.connectionState)
            .flatMap(InstantConnectionState.init(rawValue:))
            ?? .opened
          if storedState != .closed {
            try Self.saveConnectionMetadata(.opened, lastErrorMessage: nil, in: persistence, keys: keys, now: now)
          }
        }
        let connectionStatus = try? Self.connectionStatusInputs(
          in: persistence,
          keys: keys,
          knownPendingMutationCount: nil
        )
        let counts: Result<(pending: Int, all: Int), any Error>
        do {
          _ = try persistence.releaseAutomaticOutboxClaim(token: claimToken)
          counts = .success((
            pending: try persistence.countOutboxMutations(status: .pending),
            all: try persistence.countOutboxMutations()
          ))
        } catch {
          counts = .failure(error)
        }
        return (connectionStatus: connectionStatus, counts: counts)
      }
      if let connectionStatus = settled.connectionStatus {
        await publishConnectionStatus(from: connectionStatus)
      } else {
        // #1132: the settlement changed what the status reads; the next status read reads it again.
        latestConnectionStatusInputs.withLock { $0 = nil }
      }
      let remainingCounts = try settled.counts.get()
      let remainingPendingCount = remainingCounts.pending
      let remainingMutationCount = remainingCounts.all
      await leaveOperationGate()
      return InstantMutationTransportFlushResult(
        request: request,
        results: results,
        confirmed: confirmedMutations,
        failed: terminalFailures,
        pendingMutationCount: remainingPendingCount,
        mutationCount: remainingMutationCount
      )
    } catch {
      recordActorHop(.persistence)
      _ = try? await persistence.releaseAutomaticOutboxClaim(token: claimToken)
      await leaveOperationGate()
      throw error
    }
  }

  @discardableResult
  @concurrent
  public func confirmMutation(id: String) async throws -> PendingMutation {
    await enterOperationGate()
    do {
      let result = try await performConfirmMutationIfPresent(id: id)
      guard let mutation = result.mutation else {
        throw outboxMutationNotFound(id: id)
      }
      await leaveOperationGate()
      InstantDiagnostics.shared.record(
        .notice,
        subsystem: "instant-swift-data-core",
        category: "mutation",
        event: "transaction.local-confirmed",
        message: "A caller locally confirmed an outbox mutation without server-acceptance proof.",
        metadata: ["pendingMutationCount": String(result.pendingMutationCount)],
        correlationID: id
      )
      return mutation
    } catch {
      await leaveOperationGate()
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "mutation",
        event: "transaction.confirmation-failed",
        message: "Failed to apply a local outbox confirmation.",
        correlationID: id
      )
      throw error
    }
  }

  @discardableResult
  @concurrent
  public func failMutation(id: String, message: String) async throws -> PendingMutation {
    try await failMutation(
      id: id,
      failure: InstantMutationFailure(
        code: PendingMutation.failureCode(message: message),
        message: message
      )
    )
  }

  @discardableResult
  @concurrent
  package func failMutation(
    id: String,
    failure: InstantMutationFailure,
    recordsConnectionFailure: Bool = true
  ) async throws -> PendingMutation {
    await operationGate.enter()
    do {
      let mutation = try await performFailMutationWithGateHeld(
        id: id,
        failure: failure,
        recordsConnectionFailure: recordsConnectionFailure
      )
      await operationGate.leave()
      return mutation
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  /// Applies a transport terminal rejection only while this runtime still owns
  /// the exact durable delivery claim. The live socket keeps its registered
  /// queries; the local rollback publication is sufficient, matching upstream
  /// Reactor `_handleMutationError`.
  /// The live refusal path (an `error` frame for a claimed write) for tests, including its deferral of a component
  /// larger than one claim window to the next server apply.
  @concurrent
  package func failClaimedMutationForTesting(
    id: String,
    message: String,
    claimToken: String
  ) async throws -> PendingMutation? {
    try await failClaimedMutation(
      id: id,
      failure: InstantMutationFailure(code: PendingMutation.failureCode(message: message), message: message),
      requiredClaimToken: claimToken,
      recordsConnectionFailure: false
    )
  }

  private func failClaimedMutation(
    id: String,
    failure: InstantMutationFailure,
    requiredClaimToken: String,
    recordsConnectionFailure: Bool
  ) async throws -> PendingMutation? {
    for _ in 0..<5 {
      switch try await failClaimedMutationAttempt(
        id: id,
        failure: failure,
        requiredClaimToken: requiredClaimToken,
        recordsConnectionFailure: recordsConnectionFailure,
        operationGateHeld: false
      ) {
      case let .finished(mutation):
        return mutation
      case .retry:
        continue
      }
    }
    // #303: each attempt loads its state under the operation gate, releases the gate to load and prepare the
    // component, and takes it again to commit. This runtime's own local writes landed in that window every time while
    // dictation kept writing, so all five attempts went stale, and the throw ended the live receive loop: the
    // reconnect re-sent every write in flight, and the server refused them as replays. One more attempt holds the gate
    // from load to commit, so local writes wait and the refusal is recorded, as the exclusive server apply does.
    let exclusiveStartedAt = ContinuousClock.now
    try await enterOperationGateUnlessCancelled(operation: "record a refused write exclusively")
    InstantDiagnostics.shared.record(
      .warning,
      subsystem: "instant-swift-data-core",
      category: "outbox",
      event: "outbox.mutation.terminal-failure-exclusive-fallback",
      message:
        "Local writes changed the outbox during every attempt to record a refused write, so this one holds local writes until it lands.",
      metadata: ["mutationID": id],
      correlationID: id
    )
    let outcome: InstantClaimedTerminalFailureAttempt
    do {
      outcome = try await failClaimedMutationAttempt(
        id: id,
        failure: failure,
        requiredClaimToken: requiredClaimToken,
        recordsConnectionFailure: recordsConnectionFailure,
        operationGateHeld: true
      )
      await leaveOperationGate()
    } catch {
      await leaveOperationGate()
      recordExclusiveTerminalFailure(id: id, startedAt: exclusiveStartedAt, outcome: "failed")
      throw error
    }
    switch outcome {
    case let .finished(mutation):
      recordExclusiveTerminalFailure(id: id, startedAt: exclusiveStartedAt, outcome: "recorded")
      return mutation
    case .retry:
      recordExclusiveTerminalFailure(id: id, startedAt: exclusiveStartedAt, outcome: "stale")
      throw outboxChangedDuringStatusUpdate(id: id)
    }
  }

  private func recordExclusiveTerminalFailure(
    id: String,
    startedAt: ContinuousClock.Instant,
    outcome: String
  ) {
    let elapsed = startedAt.duration(to: ContinuousClock.now)
    let milliseconds = elapsed.components.seconds * 1_000
      + elapsed.components.attoseconds / 1_000_000_000_000_000
    InstantDiagnostics.shared.record(
      outcome == "recorded" ? .info : .warning,
      subsystem: "instant-swift-data-core",
      category: "outbox",
      event: "outbox.mutation.terminal-failure-exclusive-fallback-finished",
      message: "The exclusive attempt to record a refused write finished.",
      metadata: [
        "mutationID": id,
        "elapsedMilliseconds": String(milliseconds),
        "outcome": outcome,
      ],
      correlationID: id
    )
  }

  /// One attempt to record a server refusal of a claimed write. With `operationGateHeld`, the caller holds the
  /// operation gate across the whole attempt, so no local write can make it stale.
  private func failClaimedMutationAttempt(
    id: String,
    failure: InstantMutationFailure,
    requiredClaimToken: String,
    recordsConnectionFailure: Bool,
    operationGateHeld: Bool
  ) async throws -> InstantClaimedTerminalFailureAttempt {
    let state: InstantPersistenceState
    let base: InstantStorePreparationBase
    if !operationGateHeld { await operationGate.enter() }
    do {
      state = try await loadCompactStateSynchronizingStore()
      // #1035: the hot store as the gate leaves it, without copying it. A snapshot materialized every fact (sorting every
      // entity) and the rollback indexed that copy again, work in proportion to the store for a one-row rollback.
      base = await store.preparationBase()
      if !operationGateHeld { await operationGate.leave() }
    } catch {
      if !operationGateHeld { await operationGate.leave() }
      throw error
    }

    recordActorHop(.persistence)
    let load = try await persistence.loadClaimedTerminalFailureComponent(
      id: id,
      claimToken: requiredClaimToken,
      expectedStoreRevision: state.storeRevision,
      expectedAttributeRevision: state.attributeRevision
    )
    await configuration.onClaimedTerminalFailureLoadedForTesting?(operationGateHeld)
    switch load {
    case .alreadyTerminal:
      return .finished(nil)

    case .staleClaim:
      recordActorHop(.persistence)
      guard try await persistence.outboxClaimMatches(
        id: id,
        token: requiredClaimToken
      ) else { return .finished(nil) }
      return .retry

    case let .normalizationRequired(firstMutationID):
      recordActorHop(.persistence)
      let normalization = try await persistence.normalizeOptimisticEffectMetadata(
        startingAtMutationID: firstMutationID
      )
      if normalization.normalizedMutationIDs.isEmpty,
        let blockedMutationID = normalization.blockedMutationID
      {
        throw InstantError(
          code: .persistenceFailed,
          operation: "normalize terminal failure component",
          localID: blockedMutationID,
          message:
            "Mutation '\(blockedMutationID)' cannot prove its optimistic effect from the bounded durable body.",
          recovery:
            "Preserve the durable row and run an authoritative refresh before retrying its rejection."
        )
      }
      return .retry

    case let .componentLimitExceeded(mutationCountAtLeast, encodedBodyByteCountAtLeast):
      if !operationGateHeld { await operationGate.enter() }
      do {
        // This branch records the failure without the component, so the outbox it saw before the gate was
        // released does not matter; the row's claim token is the guard. The revision read before the gate let any
        // local write in between make the commit stale, five times in a row while dictation kept writing (#303).
        recordActorHop(.persistence)
        let outboxRevision = try await persistence.currentOutboxRevision()
        recordActorHop(.persistence)
        guard let application = try await persistence.failOutboxMutationsForDelivery(
          [id: failure],
          failureAttributeRevision: nil,
          claimToken: requiredClaimToken,
          expectedOutboxRevision: outboxRevision,
          metadataEntries: connectionFailureMetadataEntries(
            for: failure,
            recordsConnectionFailure: recordsConnectionFailure
          )
        ) else {
          if !operationGateHeld { await operationGate.leave() }
          return .retry
        }
        guard let failedMutation = application.mutations.first(where: { $0.id == id }) else {
          recordActorHop(.persistence)
          let stillOwnsClaim = try await persistence.outboxClaimMatches(
            id: id,
            token: requiredClaimToken
          )
          if !operationGateHeld { await operationGate.leave() }
          guard stillOwnsClaim else { return .finished(nil) }
          return .retry
        }
        InstantDiagnostics.shared.record(
          .notice,
          subsystem: "instant-swift-data-core",
          category: "outbox",
          event: "outbox.mutation.terminal-component-deferred",
          message:
            "Recorded a terminal mutation failure without loading its oversized optimistic component.",
          metadata: [
            "mutationID": id,
            "componentMutationCountAtLeast": String(mutationCountAtLeast),
            "componentEncodedBodyByteCountAtLeast": String(encodedBodyByteCountAtLeast),
            "decodedBodyCount": String(application.decodedBodyCount),
            "decodedBodyByteCount": String(application.decodedBodyByteCount),
          ],
          correlationID: id
        )
        recordActorHop(.outbox)
        await outbox.remove(id: failedMutation.id)
        _ = try? await publishConnectionStatusWithGateHeld()
        await publishMutationLifecycle(failedMutation)
        if !operationGateHeld { await operationGate.leave() }
        return .finished(failedMutation)
      } catch {
        if !operationGateHeld { await operationGate.leave() }
        throw error
      }

    case let .ready(component):
      let removal = try await prepareClaimedTerminalFailureComponent(
        component,
        failure: failure,
        base: base
      )
      if !operationGateHeld { await operationGate.enter() }
      do {
        recordActorHop(.persistence)
        let commit = try await persistence.commitClaimedTerminalFailure(
          targetID: id,
          claimToken: requiredClaimToken,
          expectedStoreRevision: component.expectedStoreRevision,
          expectedAttributeRevision: state.attributeRevision,
          expectedComponentRowRevisions: component.rowRevisions,
          expectedComponentIDs: component.ids,
          failedMutation: removal.failedMutation,
          rebasedSuccessors: removal.rebasedSuccessors,
          changedEntityTriples: removal.prepared?.changedEntityTriples ?? [:],
          changedFactScope: removal.prepared?.factScope ?? InstantFactScope(),
          metadataEntries: connectionFailureMetadataEntries(
            for: failure,
            recordsConnectionFailure: recordsConnectionFailure
          )
        )
        guard let commit else {
          recordActorHop(.persistence)
          let stillOwnsClaim = try await persistence.outboxClaimMatches(
            id: id,
            token: requiredClaimToken
          )
          if !operationGateHeld { await operationGate.leave() }
          guard stillOwnsClaim else { return .finished(nil) }
          return .retry
        }
        if commit.didChange {
          if let prepared = removal.prepared {
            recordActorHop(.store)
            _ = await store.commitAndPublish(prepared)
          }
          let installedRevisions = installedStoreRevisions.snapshot()
          installedStoreRevisions.install(
            storeRevision: component.expectedStoreRevision + 1,
            attributeRevision: installedRevisions.attributes
          )
          recordActorHop(.outbox)
          if let failedMutation = commit.failedMutation {
            await outbox.remove(id: failedMutation.id)
          }
          for successor in commit.rebasedSuccessors {
            await outbox.replaceIfPresent(successor)
          }
          _ = try? await publishConnectionStatusWithGateHeld()
          if let failedMutation = commit.failedMutation {
            await publishMutationLifecycle(failedMutation)
          }
        }
        if !operationGateHeld { await operationGate.leave() }
        return .finished(commit.failedMutation)
      } catch {
        if !operationGateHeld { await operationGate.leave() }
        throw error
      }
    }
  }

  /// Loads persistence metadata without allowing a newer SQLite revision to
  /// advance the compact cache past the hot `InstantStore` actor.
  ///
  /// `SQLitePersistenceStore` deliberately drops triples after a disk load.
  /// Every runtime path that can observe that load must therefore install the
  /// returned full store snapshot before a later cache hit is treated as
  /// authoritative. Otherwise a read-only outbox inspection can make the next
  /// local query or mutation use a stale actor snapshot.
  private func loadCompactStateSynchronizingStore() async throws -> InstantPersistenceState {
    let installedRevisions = installedStoreRevisions.snapshot()
    let loaded = try await persistence.loadStateWithSource(
      installedStoreRevision: installedRevisions.store,
      installedAttributeRevision: installedRevisions.attributes
    )
    await adoptPersistedStoreIfNeeded(loaded.storeAdoption)
    installedStoreRevisions.install(
      storeRevision: loaded.state.storeRevision,
      attributeRevision: loaded.state.attributeRevision
    )
    return loaded.state
  }

  /// ``loadCompactStateSynchronizingStore()`` and the reads that follow it, in one persistence turn (#403). `then`
  /// runs on the store right after the state load, with the loaded state; the hot store adopts the load afterwards,
  /// which no SQLite read depends on. Records its one hop.
  private func loadCompactStateSynchronizingStore<Then: Sendable>(
    then: @escaping @Sendable (isolated SQLitePersistenceStore, InstantPersistenceState) throws -> Then
  ) async throws -> (state: InstantPersistenceState, then: Then) {
    let installedRevisions = installedStoreRevisions.snapshot()
    let loaded = try await withPersistence { persistence in
      let load = try persistence.loadStateWithSource(
        installedStoreRevision: installedRevisions.store,
        installedAttributeRevision: installedRevisions.attributes
      )
      return (load: load, then: try then(persistence, load.state))
    }
    await adoptPersistedStoreIfNeeded(loaded.load.storeAdoption)
    installedStoreRevisions.install(
      storeRevision: loaded.load.state.storeRevision,
      attributeRevision: loaded.load.state.attributeRevision
    )
    return (loaded.load.state, loaded.then)
  }

  /// Every caller holds the operation gate.
  private func adoptPersistedStoreIfNeeded(
    _ adoption: InstantPersistenceStoreAdoption
  ) async {
    if case .none = adoption { return }
    // #1133: the hot store takes what another connection wrote to SQLite, so until it has, a hydration that read those
    // values without the gate waits for this holder, whatever the holder named.
    let named = operationGate.holderWrites
    operationGate.markHolderWrites(nil)
    defer { operationGate.markHolderWrites(named) }
    switch adoption {
    case .none:
      break

    case let .attributes(attributes):
      recordActorHop(.store)
      _ = await store.replaceAttributes(attributes)

    case let .snapshot(snapshot):
      recordActorHop(.store)
      await replaceStoreSnapshot(snapshot)
    }
  }

  private func replaceStoreSnapshot(_ snapshot: InstantStoreSnapshot) async {
    storeAdoptionMetrics.recordStoreSnapshotReplacement()
    await store.replaceSnapshot(snapshot)
  }

  /// Cross-file query helpers use this gate-owning entry point so an external
  /// SQLite revision and the hot store actor become visible as one local state
  /// transition.
  @concurrent
  package func attributesForInfiniteQueryValidation() async throws -> [InstantAttribute] {
    try await enterOperationGateUnlessCancelled(
      operation: "validate infinite query attributes"
    )
    do {
      let attributes = try await loadCompactStateSynchronizingStore().snapshot.store.attributes
      try Task.checkCancellation()
      await leaveOperationGate()
      return attributes
    } catch {
      await leaveOperationGate()
      throw error
    }
  }

  /// Reconstructs durable mutation bodies while preserving the same
  /// store-revision synchronization invariant as compact runtime loads.
  private func loadStateWithDurableOutboxSynchronizingStore() async throws
    -> InstantPersistenceState
  {
    for _ in 0..<5 {
      let installedRevisions = installedStoreRevisions.snapshot()
      let loaded = try await persistence.loadStateWithSource(
        installedStoreRevision: installedRevisions.store,
        installedAttributeRevision: installedRevisions.attributes
      )
      await adoptPersistedStoreIfNeeded(loaded.storeAdoption)
      installedStoreRevisions.install(
        storeRevision: loaded.state.storeRevision,
        attributeRevision: loaded.state.attributeRevision
      )
      guard let outbox = try await persistence.loadOutboxMutations(
        statuses: [.pending, .confirmed, .failed],
        expectedStoreRevision: loaded.state.storeRevision,
        expectedOutboxRevision: loaded.state.outboxRevision
      ) else { continue }
      var state = loaded.state
      state.snapshot.outbox = outbox
      return state
    }
    throw outboxChangedDuringInspection()
  }

  /// Persistence memory cache may thin `store.triples` (dual-residency P2.1). When
  /// empty, InstantStore is the authoritative in-memory corpus.
  private func authoritativeStoreSnapshot(
    from state: InstantPersistenceState
  ) async -> InstantStoreSnapshot {
    if state.snapshot.store.triples.isEmpty {
      return await store.snapshot()
    }
    return state.snapshot.store
  }

  private func performFailMutationWithGateHeld(
    id: String,
    failure: InstantMutationFailure,
    recordsConnectionFailure: Bool = true
  ) async throws -> PendingMutation {
    guard let mutation = try await performFailMutationWithGateHeld(
      id: id,
      failure: failure,
      recordsConnectionFailure: recordsConnectionFailure,
      requiredClaimToken: nil
    ) else {
      throw outboxMutationNotFound(id: id)
    }
    return mutation
  }

  private func performFailMutationWithGateHeld(
    id: String,
    failure: InstantMutationFailure,
    recordsConnectionFailure: Bool,
    requiredClaimToken: String?
  ) async throws -> PendingMutation? {
    for _ in 0..<5 {
      if let requiredClaimToken {
        recordActorHop(.persistence)
        guard try await persistence.outboxClaimMatches(
          id: id,
          token: requiredClaimToken
        ) else { return nil }
      }
      let state = try await loadStateWithDurableOutboxSynchronizingStore()
      guard let original = state.snapshot.outbox.first(where: { $0.id == id }),
        let update = InstantOutbox.failing(
          id: id,
          failure: failure,
          in: state.snapshot.outbox
        )
      else {
        if requiredClaimToken != nil { return nil }
        await outbox.replace(with: state.snapshot.outbox)
        throw outboxMutationNotFound(id: id)
      }
      let receiptValidationCandidates = state.snapshot.outbox.filter { candidate in
        candidate.id == original.id
          || (
            PendingMutation.creationOrder(original, candidate)
              && candidate.status != .failed
              && candidate.optimisticOverlayState != .removed
          )
      }
      recordActorHop(.persistence)
      let receiptValidation = try await persistence.validatePreparedOptimisticEffectReceipts(
        receiptValidationCandidates,
        expectedOutboxRevision: state.outboxRevision
      )
      guard receiptValidation.matchesOutboxRevision else { continue }
      if let untrustedMutationID = receiptValidation.firstUntrustedMutationID {
        await outbox.replace(with: state.snapshot.outbox)
        throw unknownOptimisticOverlayState(
          id: untrustedMutationID,
          operation: "fail outbox mutation"
        )
      }
      let storeSnapshot = await authoritativeStoreSnapshot(from: state)
      let removal = try await prepareTerminalFailureRemoval(
        original: original,
        failedMutations: update.mutations,
        snapshot: storeSnapshot
      )
      let metadataEntries = connectionFailureMetadataEntries(
        for: failure,
        recordsConnectionFailure: recordsConnectionFailure
      )
      let nextSnapshot = InstantPersistenceSnapshot(
        store: removal.prepared?.snapshot ?? storeSnapshot,
        outbox: removal.mutations
      )
      let didSave = try await persistence.saveSnapshot(
        nextSnapshot,
        replacing: InstantPersistenceSnapshot(
          store: removal.replacingStoreSnapshot,
          outbox: state.snapshot.outbox
        ),
        metadataEntries: metadataEntries,
        requiredOutboxClaimMutationID: requiredClaimToken == nil ? nil : id,
        requiredOutboxClaimToken: requiredClaimToken,
        expectedStoreRevision: state.storeRevision,
        expectedAttributeRevision: state.attributeRevision,
        expectedOutboxRevision: state.outboxRevision
      )
      if didSave {
        if let prepared = removal.prepared {
          _ = await store.commitAndPublish(prepared)
        }
        installedStoreRevisions.install(
          storeRevision: state.storeRevision + 1,
          attributeRevision: state.attributeRevision + 1
        )
        await outbox.replace(with: removal.mutations)
        _ = try? await publishConnectionStatusWithGateHeld()
        await publishMutationLifecycle(removal.failedMutation)
        return removal.failedMutation
      }
      if let requiredClaimToken {
        recordActorHop(.persistence)
        guard try await persistence.outboxClaimMatches(
          id: id,
          token: requiredClaimToken
        ) else { return nil }
      }
    }

    throw outboxChangedDuringStatusUpdate(id: id)
  }

  private func connectionFailureMetadataEntries(
    for failure: InstantMutationFailure,
    recordsConnectionFailure: Bool
  ) -> [InstantPersistenceMetadataEntry] {
    guard recordsConnectionFailure else { return [] }
    forgetConnectionStatusInputs()
    let now = configuration.now()
    return [
      InstantPersistenceMetadataEntry(
        key: connectionStateMetadataKey,
        value: InstantConnectionState.errored.rawValue,
        updatedAt: now
      ),
      InstantPersistenceMetadataEntry(
        key: connectionLastErrorMetadataKey,
        value: failure.message,
        updatedAt: now
      ),
    ] + (InstantConnectionFailure(kind: .other, sinceMilliseconds: now.milliseconds, detail: failure.message).storedJSON
      .map { [InstantPersistenceMetadataEntry(key: connectionFailureMetadataKey, value: $0, updatedAt: now)] } ?? [])
  }

  /// Peels and replays only the transitive optimistic component selected from
  /// SQLite metadata. This preparation deliberately runs outside the operation
  /// gate; the subsequent targeted commit re-proves the complete component and
  /// every row revision before publishing it.
  private func prepareClaimedTerminalFailureComponent(
    _ component: InstantTerminalFailureComponent,
    failure: InstantMutationFailure,
    base: InstantStorePreparationBase
  ) async throws -> (
    prepared: PreparedStoreMutation?,
    failedMutation: PendingMutation,
    rebasedSuccessors: [PendingMutation]
  ) {
    let original = component.target
    var failedMutation = original
    failedMutation.status = .failed
    failedMutation.failureMessage = failure.message
    failedMutation.failure = failure
    failedMutation.serverTransactionID = nil
    failedMutation.confirmationSource = nil

    let failedRollback: InstantStoreTransaction
    switch original.optimisticEffectReceipt {
    case .unknown:
      throw unknownOptimisticOverlayState(
        id: original.id,
        operation: "reject claimed mutation"
      )

    case .noCurrentMaterializedEffect:
      failedMutation.optimisticOverlayState = .removed
      failedMutation.rollbackTransaction = nil
      return (nil, failedMutation, component.successors)

    case let .materialized(rollback):
      failedRollback = rollback
      failedMutation.optimisticOverlayState = .removed
      failedMutation.rollbackTransaction = nil
    }

    var rebasedSuccessors = component.successors.sorted(by: PendingMutation.creationOrder)
    let besideMemory = try await factsBesideMemoryForPreparing(
      [failedRollback]
        + rebasedSuccessors.compactMap(\.rollbackTransaction)
        + rebasedSuccessors.map(\.transaction)
    )
    // Deferred values join a copy of the base's indexes, marked for removal again when the result is installed, as
    // `prepareCurrent(_:hydratingDeferredValues:loadingFactsKeptOnDisk:)` does for a local write; facts kept on disk of
    // entities memory lacks join it and stay (#1165).
    var hydratedBase = base
    if !besideMemory.isEmpty {
      hydratedBase.indexes.hydrateDeferredValues(besideMemory.deferredValues, attributes: hydratedBase.attributes)
      hydratedBase.indexes.loadFactsKeptOnDisk(besideMemory.keptOnDisk, attributes: hydratedBase.attributes)
    }
    var prepared: PreparedStoreMutation?
    var changedEntityIDs: Set<String> = []
    var changedFactScope = InstantFactScope()

    for successor in rebasedSuccessors.reversed() {
      let rollback: InstantStoreTransaction
      switch successor.optimisticEffectReceipt {
      case .unknown:
        throw InstantError(
          code: .persistenceFailed,
          operation: "reject claimed mutation",
          localID: successor.id,
          message:
            "Successor mutation '\(successor.id)' has no durable effect receipt.",
          recovery:
            "Preserve the component and use an app-owned persistence reset or rebuild instead of guessing its local effect."
        )

      case .noCurrentMaterializedEffect:
        continue

      case let .materialized(materializedRollback):
        rollback = materializedRollback
      }
      let next = if let prepared {
        try await store.prepare(rollback, applyingTo: prepared)
      } else {
        try await store.prepare(rollback, applyingTo: hydratedBase)
      }
      changedEntityIDs.formUnion(next.result.changedEntityIDs)
      changedFactScope.formUnion(next.factScope.completed(over: next.result.changedEntityIDs))
      prepared = next
    }

    // What a refused write restores is the base as this device knows it; server facts must win against it (#296).
    let restoredFailure = Self.restoredAsBase(failedRollback)
    let removedFailure = if let prepared {
      try await store.prepare(restoredFailure, applyingTo: prepared)
    } else {
      try await store.prepare(restoredFailure, applyingTo: hydratedBase)
    }
    changedEntityIDs.formUnion(removedFailure.result.changedEntityIDs)
    changedFactScope.formUnion(
      removedFailure.factScope.completed(over: removedFailure.result.changedEntityIDs)
    )
    var replayPrepared = removedFailure

    for index in rebasedSuccessors.indices {
      var successor = rebasedSuccessors[index]
      let newestTimestamp = replayPrepared.indexes.newestTransactionTimeMilliseconds ?? 0
      let optimisticTimestamp = InstantTimestamp(
        milliseconds: newestTimestamp == Int64.max ? newestTimestamp : newestTimestamp + 1
      )
      let operations = Self.rebaseDurableTransaction(
        in: &successor,
        at: optimisticTimestamp
      )
      var replayRollback: InstantStoreTransaction?
      if !operations.isEmpty {
        let replay = try await store.prepare(
          InstantStoreTransaction(id: successor.transaction.id, operations: operations),
          applyingTo: replayPrepared
        )
        changedEntityIDs.formUnion(replay.result.changedEntityIDs)
        changedFactScope.formUnion(replay.factScope.completed(over: replay.result.changedEntityIDs))
        replayRollback = Self.rollbackTransaction(
          mutationID: successor.id,
          prepared: replay
        )
        replayPrepared = replay
      }
      Self.installPreparedOptimisticEffect(
        in: &successor,
        rollback: replayRollback
      )
      rebasedSuccessors[index] = successor
    }

    return (
      PreparedStoreMutation(
        result: InstantStoreMutationResult(
          transactionID: failedRollback.id,
          changedEntityIDs: changedEntityIDs,
          tripleCount: replayPrepared.indexes.tripleCount,
          emissions: []
        ),
        sequence: replayPrepared.sequence,
        attributes: replayPrepared.attributes,
        indexes: replayPrepared.indexes,
        factScope: changedFactScope
      ),
      failedMutation,
      rebasedSuccessors
    )
  }

  private func prepareTerminalFailureRemoval(
    original: PendingMutation,
    failedMutations: [PendingMutation],
    snapshot: InstantStoreSnapshot
  ) async throws -> (
    prepared: PreparedStoreMutation?,
    replacingStoreSnapshot: InstantStoreSnapshot,
    mutations: [PendingMutation],
    failedMutation: PendingMutation
  ) {
    guard let failedIndex = failedMutations.firstIndex(where: { $0.id == original.id }) else {
      throw outboxMutationNotFound(id: original.id)
    }
    var mutations = failedMutations
    var failedMutation = mutations[failedIndex]

    let failedRollback: InstantStoreTransaction
    switch original.optimisticEffectReceipt {
    case .unknown:
      // A pre-receipt row cannot tell us whether its optimistic writes are still materialized.
      // Preserve both the cache and durable row as a manual-repair barrier. A transaction id is
      // correlation, not a safe inverse operation, so no automatic refresh may guess the state.
      mutations[failedIndex] = failedMutation
      return (nil, snapshot, mutations, failedMutation)

    case .noCurrentMaterializedEffect:
      failedMutation.optimisticOverlayState = .removed
      failedMutation.rollbackTransaction = nil
      mutations[failedIndex] = failedMutation
      return (nil, snapshot, mutations, failedMutation)

    case let .materialized(rollback):
      failedRollback = rollback
      failedMutation.optimisticOverlayState = .removed
      failedMutation.rollbackTransaction = nil
      mutations[failedIndex] = failedMutation
    }

    let successors = mutations.sorted(by: PendingMutation.creationOrder).filter { mutation in
      PendingMutation.creationOrder(original, mutation)
        && mutation.status != .failed
        && mutation.optimisticOverlayState != .removed
    }
    let besideMemory = try await factsBesideMemoryForPreparing(
      [failedRollback]
        + successors.compactMap(\.rollbackTransaction)
        + successors.map(\.transaction)
    )
    var hydratedSnapshot = configuration.deferredValueResidency.hydrating(
      snapshot,
      with: besideMemory.deferredValues
    )
    // #1165: the entities these writes name that memory lacks, whole, as a local write prepares against them.
    hydratedSnapshot.triples += besideMemory.keptOnDisk
    var prepared: PreparedStoreMutation?
    var changedEntityIDs: Set<String> = []
    var changedFactScope = InstantFactScope()

    // Strip successors in reverse so the rejected layer's exact inverse is applied to the state it
    // originally covered. Replaying them below rebuilds each successor inverse over the new base.
    for successor in successors.reversed() {
      let rollback: InstantStoreTransaction
      switch successor.optimisticEffectReceipt {
      case .unknown:
        throw unknownOptimisticOverlayState(id: successor.id, operation: "reject mutation")
      case .noCurrentMaterializedEffect:
        continue
      case let .materialized(materializedRollback):
        rollback = materializedRollback
      }
      let next = if let prepared {
        try await store.prepare(rollback, applyingTo: prepared)
      } else {
        try await store.prepare(rollback, applyingTo: hydratedSnapshot)
      }
      changedEntityIDs.formUnion(next.result.changedEntityIDs)
      changedFactScope.formUnion(next.factScope.completed(over: next.result.changedEntityIDs))
      prepared = next
    }

    // What a refused write restores is the base as this device knows it; server facts must win against it (#296).
    let restoredFailure = Self.restoredAsBase(failedRollback)
    let removedFailure = if let prepared {
      try await store.prepare(restoredFailure, applyingTo: prepared)
    } else {
      try await store.prepare(restoredFailure, applyingTo: hydratedSnapshot)
    }
    changedEntityIDs.formUnion(removedFailure.result.changedEntityIDs)
    changedFactScope.formUnion(
      removedFailure.factScope.completed(over: removedFailure.result.changedEntityIDs)
    )
    var replayPrepared = removedFailure

    for successor in successors {
      guard let successorIndex = mutations.firstIndex(where: { $0.id == successor.id }) else {
        continue
      }
      var rebasedSuccessor = mutations[successorIndex]
      let newestTimestamp = replayPrepared.indexes.newestTransactionTimeMilliseconds ?? 0
      let optimisticTimestamp = InstantTimestamp(
        milliseconds: newestTimestamp == Int64.max ? newestTimestamp : newestTimestamp + 1
      )
      let operations = Self.rebaseDurableTransaction(
        in: &rebasedSuccessor,
        at: optimisticTimestamp
      )
      var replayRollback: InstantStoreTransaction?
      if !operations.isEmpty {
        let replay = try await store.prepare(
          InstantStoreTransaction(id: rebasedSuccessor.transaction.id, operations: operations),
          applyingTo: replayPrepared
        )
        changedEntityIDs.formUnion(replay.result.changedEntityIDs)
        changedFactScope.formUnion(replay.factScope.completed(over: replay.result.changedEntityIDs))
        replayRollback = Self.rollbackTransaction(
          mutationID: rebasedSuccessor.id,
          prepared: replay
        )
        replayPrepared = replay
      }
      Self.installPreparedOptimisticEffect(
        in: &rebasedSuccessor,
        rollback: replayRollback
      )
      mutations[successorIndex] = rebasedSuccessor
    }

    return (
      PreparedStoreMutation(
        result: InstantStoreMutationResult(
          transactionID: failedRollback.id,
          changedEntityIDs: changedEntityIDs,
          tripleCount: replayPrepared.indexes.tripleCount,
          emissions: []
        ),
        sequence: replayPrepared.sequence,
        attributes: replayPrepared.attributes,
        indexes: replayPrepared.indexes,
        factScope: changedFactScope
      ),
      hydratedSnapshot,
      mutations,
      failedMutation
    )
  }

  /// Removes one server-rejected mutation and its still-visible optimistic writes after its caller
  /// has explicitly handled the failure.
  ///
  /// Instant's TypeScript reactor deletes a rejected mutation in `_handleMutationError` before
  /// rejecting the transaction promise. Instant Swift Data adapts that behavior by retaining a
  /// durable failed row for diagnostics and retry by default, and only deleting it through this
  /// package-scoped acknowledgement boundary after the caller returns `.discard`.
  @discardableResult
  @concurrent
  package func discardFailedMutation(
    id: String,
    allowingActiveDisposition: Bool = false
  ) async throws -> PendingMutation {
    await operationGate.enter()
    do {
      let hasActiveRetryReservation = await automaticMutationRetryReservations.contains(id)
      guard allowingActiveDisposition || !hasActiveRetryReservation
      else {
        throw activeMutationDispositionError(
          id: id,
          operation: "discard failed outbox mutation"
        )
      }
      if let discarded = try await discardFailedMutationByItsRow(id: id) {
        _ = try? await publishConnectionStatusWithGateHeld()
        await operationGate.leave()
        return discarded
      }
      for _ in 0..<5 {
        let state = try await loadStateWithDurableOutboxSynchronizingStore()
        guard let mutation = state.snapshot.outbox.first(where: { $0.id == id }) else {
          await outbox.replace(with: state.snapshot.outbox)
          throw InstantError(
            code: .validationFailed,
            operation: "discard failed outbox mutation",
            localID: id,
            message: "The failed outbox mutation '\(id)' was not found.",
            recovery: "Inspect the current outbox and discard only a retained failed mutation."
          )
        }
        guard mutation.status == .failed,
          let update = InstantOutbox.discardingFailed(id: id, in: state.snapshot.outbox)
        else {
          await outbox.replace(with: state.snapshot.outbox)
          throw InstantError(
            code: .validationFailed,
            operation: "discard failed outbox mutation",
            localID: id,
            message: "The outbox mutation '\(id)' is \(mutation.status.rawValue), not failed.",
            recovery: "Wait for a server rejection before explicitly discarding the mutation."
          )
        }
        if case .unknown = mutation.optimisticEffectReceipt {
          await outbox.replace(with: state.snapshot.outbox)
          throw unknownOptimisticOverlayState(
            id: id,
            operation: "discard failed outbox mutation"
          )
        }
        let receiptValidationCandidates = state.snapshot.outbox.filter { candidate in
          candidate.id == mutation.id
            || (
              PendingMutation.creationOrder(mutation, candidate)
                && candidate.status != .failed
                && candidate.optimisticOverlayState != .removed
            )
        }
        recordActorHop(.persistence)
        let receiptValidation = try await persistence.validatePreparedOptimisticEffectReceipts(
          receiptValidationCandidates,
          expectedOutboxRevision: state.outboxRevision
        )
        guard receiptValidation.matchesOutboxRevision else { continue }
        if let untrustedMutationID = receiptValidation.firstUntrustedMutationID {
          await outbox.replace(with: state.snapshot.outbox)
          throw unknownOptimisticOverlayState(
            id: untrustedMutationID,
            operation: "discard failed outbox mutation"
          )
        }
        let storeSnapshot = await authoritativeStoreSnapshot(from: state)
        let removal = try await prepareTerminalFailureRemoval(
          original: mutation,
          failedMutations: state.snapshot.outbox,
          snapshot: storeSnapshot
        )
        let remainingMutations = removal.mutations.filter { $0.id != id }
        let nextSnapshot = InstantPersistenceSnapshot(
          store: removal.prepared?.snapshot ?? storeSnapshot,
          outbox: remainingMutations
        )
        let didSave = try await persistence.saveSnapshot(
          nextSnapshot,
          replacing: InstantPersistenceSnapshot(
            store: removal.replacingStoreSnapshot,
            outbox: state.snapshot.outbox
          ),
          metadataEntries: [],
          expectedStoreRevision: state.storeRevision,
          expectedAttributeRevision: state.attributeRevision,
          expectedOutboxRevision: state.outboxRevision
        )
        if didSave {
          await outbox.replace(with: remainingMutations)
          if let prepared = removal.prepared {
            _ = await store.commitAndPublish(prepared)
          }
          installedStoreRevisions.install(
            storeRevision: state.storeRevision + 1,
            attributeRevision: state.attributeRevision + 1
          )
          _ = try? await publishConnectionStatusWithGateHeld()
          await operationGate.leave()
          return update.mutation
        }
      }

      throw InstantError(
        code: .persistenceFailed,
        operation: "discard failed outbox mutation",
        localID: id,
        message: "The local outbox changed repeatedly while discarding mutation '\(id)'.",
        recovery: "Retry after inspecting the current outbox."
      )
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  /// Discards the failed mutation `id` by its row alone when its receipt records no materialized effect (a live
  /// refusal's rollback already ran), or returns nil for the general path below: a row this cannot prove (missing, not
  /// failed, an effect still materialized or unknown, a receipt it cannot trust, an outbox that changed under it).
  /// Later writes are not read: a discard that changes nothing in the store touches none of them. Call with the
  /// operation gate held.
  ///
  /// #1103 (2026-10-24): every discard loaded and decoded the whole durable outbox, copied every resident fact, diffed
  /// both copies into SQLite and dropped the cache, though for this case the store does not change: 112 ms of the
  /// operation gate on the phone-shaped store as launched and 1.7 s once the whole `$files` list had loaded (#1072's
  /// fixture), and the consuming app's recovery discards up to 32 refused writes at a time.
  private func discardFailedMutationByItsRow(id: String) async throws -> PendingMutation? {
    let state = try await loadCompactStateSynchronizingStore()
    guard
      let mutation = try await persistence.loadOutboxMutations(
        statuses: [.failed],
        ids: [id],
        limit: 1,
        expectedStoreRevision: state.storeRevision,
        expectedOutboxRevision: state.outboxRevision
      )?.first,
      mutation.status == .failed,
      case .noCurrentMaterializedEffect = mutation.optimisticEffectReceipt
    else { return nil }
    recordActorHop(.persistence)
    let validation = try await persistence.validatePreparedOptimisticEffectReceipts(
      [mutation],
      expectedOutboxRevision: state.outboxRevision
    )
    guard validation.matchesOutboxRevision, validation.firstUntrustedMutationID == nil else { return nil }
    guard
      try await persistence.removeFailedMutationWithoutEffect(
        id: id,
        expectedStoreRevision: state.storeRevision,
        expectedAttributeRevision: state.attributeRevision,
        expectedOutboxRevision: state.outboxRevision
      )
    else { return nil }
    await outbox.remove(id: id)
    return mutation
  }

  @concurrent
  package func withAutomaticMutationRetrySuspended<Result: Sendable>(
    id: String,
    operation: @Sendable () async throws -> Result
  ) async rethrows -> Result {
    await automaticMutationRetryReservations.reserve(id)
    do {
      let result = try await operation()
      await automaticMutationRetryReservations.release(id)
      return result
    } catch {
      await automaticMutationRetryReservations.release(id)
      throw error
    }
  }

  private func performRetryMutationWithGateHeld(
    id: String,
    requiringFailedStatus: Bool = false
  ) async throws -> PendingMutation {
    for _ in 0..<5 {
      recordActorHop(.persistence)
      let state = try await loadStateWithDurableOutboxSynchronizingStore()
      guard let original = state.snapshot.outbox.first(where: { $0.id == id }),
        let update = InstantOutbox.retrying(id: id, in: state.snapshot.outbox)
      else {
        recordActorHop(.outbox)
        await outbox.replace(with: state.snapshot.outbox)
        throw outboxMutationNotFound(id: id)
      }
      guard !requiringFailedStatus || original.status == .failed else {
        recordActorHop(.outbox)
        await outbox.replace(with: state.snapshot.outbox)
        throw InstantError(
          code: .validationFailed,
          operation: "retry failed outbox mutation",
          localID: id,
          localMutationDisposition: .retainedUnknown,
          message: "The outbox mutation '\(id)' is \(original.status.rawValue), not failed.",
          recovery: "Refresh the failed-mutation list and retry only a retained failed mutation."
        )
      }
      if case .unknown = original.optimisticEffectReceipt {
        recordActorHop(.outbox)
        await outbox.replace(with: state.snapshot.outbox)
        throw unknownOptimisticOverlayState(id: id, operation: "retry outbox mutation")
      }
      recordActorHop(.persistence)
      let receiptValidation = try await persistence.validatePreparedOptimisticEffectReceipts(
        [original],
        expectedOutboxRevision: state.outboxRevision
      )
      guard receiptValidation.matchesOutboxRevision else { continue }
      if let untrustedMutationID = receiptValidation.firstUntrustedMutationID {
        recordActorHop(.outbox)
        await outbox.replace(with: state.snapshot.outbox)
        throw unknownOptimisticOverlayState(
          id: untrustedMutationID,
          operation: "retry outbox mutation"
        )
      }

      var retriedMutation = update.mutation
      var retriedMutations = update.mutations
      let shouldReapplyOptimisticOverlay =
        original.optimisticOverlayState == .removed
      let preparedRetry: PreparedStoreMutation?
      if shouldReapplyOptimisticOverlay {
        let retryStoreSnapshot = await authoritativeStoreSnapshot(from: state)
        let newestTimestamp = retryStoreSnapshot.triples.reduce(Int64.min) { newest, triple in
          max(newest, triple.txTime.milliseconds)
        }
        let optimisticTimestamp = InstantTimestamp(
          milliseconds: newestTimestamp == Int64.max
            ? newestTimestamp
            : max(newestTimestamp, 0) + 1
        )
        let operations = Self.rebaseDurableTransaction(
          in: &retriedMutation,
          at: optimisticTimestamp
        )
        var retryRollback: InstantStoreTransaction?
        if operations.isEmpty {
          preparedRetry = nil
        } else {
          let retryTransaction = InstantStoreTransaction(
            id: retriedMutation.transaction.id,
            operations: operations
          )
          let besideMemory = try await factsBesideMemoryForPreparing(retryTransaction)
          recordActorHop(.store)
          let prepared = try await store.prepareCurrent(
            retryTransaction,
            hydratingDeferredValues: besideMemory.deferredValues,
            loadingFactsKeptOnDisk: besideMemory.keptOnDisk
          )
          preparedRetry = prepared
          retryRollback = Self.rollbackTransaction(
            mutationID: retriedMutation.id,
            prepared: prepared
          )
        }
        Self.installPreparedOptimisticEffect(
          in: &retriedMutation,
          rollback: retryRollback
        )
      } else {
        preparedRetry = nil
      }
      guard let retriedIndex = retriedMutations.firstIndex(where: { $0.id == id }) else {
        throw outboxMutationNotFound(id: id)
      }
      retriedMutations[retriedIndex] = retriedMutation
      let shouldClearConnectionFailure: Bool
      if retriedMutations.contains(where: { $0.status == .failed }) {
        shouldClearConnectionFailure = false
      } else {
        shouldClearConnectionFailure = try await persistedConnectionState() != .closed
      }
      let metadataEntries =
        shouldClearConnectionFailure
        ? [
          InstantPersistenceMetadataEntry(
            key: connectionStateMetadataKey,
            value: InstantConnectionState.opened.rawValue,
            updatedAt: configuration.now()
          )
        ]
        : []
      let deletingMetadataKeys =
        shouldClearConnectionFailure
        ? [connectionLastErrorMetadataKey, connectionFailureMetadataKey]
        : []
      if shouldClearConnectionFailure { forgetConnectionStatusInputs() }

      recordActorHop(.persistence)
      let didSave: Bool
      if let preparedRetry {
        didSave = try await persistence.saveLocalMutation(
          changedEntityTriples: preparedRetry.changedEntityTriples,
          changedFactScope: preparedRetry.factScope,
          outbox: retriedMutations,
          pendingMutation: retriedMutation,
          metadataEntries: metadataEntries,
          deletingMetadataKeys: deletingMetadataKeys,
          expectedStoreRevision: state.storeRevision,
          expectedAttributeRevision: state.attributeRevision,
          expectedOutboxRevision: state.outboxRevision
        )
      } else {
        didSave = try await persistence.saveOutbox(
          retriedMutations,
          replacing: state.snapshot.outbox,
          metadataEntries: metadataEntries,
          deletingMetadataKeys: deletingMetadataKeys,
          expectedStoreRevision: state.storeRevision,
          expectedOutboxRevision: state.outboxRevision
        )
      }
      guard didSave else { continue }

      if let preparedRetry {
        recordActorHop(.store)
        _ = await store.commitAndPublish(preparedRetry)
        installedStoreRevisions.install(
          storeRevision: state.storeRevision + 1,
          attributeRevision: state.attributeRevision
        )
      }
      recordActorHop(.outbox)
      await outbox.replace(with: retriedMutations)
      _ = try? await publishConnectionStatusWithGateHeld()
      return retriedMutation
    }

    throw outboxChangedDuringStatusUpdate(id: id)
  }

  @discardableResult
  @concurrent
  public func retryMutation(id: String) async throws -> PendingMutation {
    await operationGate.enter()
    do {
      guard await !automaticMutationRetryReservations.contains(id) else {
        throw activeMutationDispositionError(
          id: id,
          operation: "retry outbox mutation"
        )
      }
      let mutation = try await performRetryMutationWithGateHeld(id: id)
      await operationGate.leave()
      await startLiveMutationDeliveryIfNeeded()
      return mutation
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  @discardableResult
  @concurrent
  package func retryFailedMutation(id: String) async throws -> PendingMutation {
    await operationGate.enter()
    do {
      guard await !automaticMutationRetryReservations.contains(id) else {
        throw activeMutationDispositionError(
          id: id,
          operation: "retry failed outbox mutation"
        )
      }
      let mutation = try await performRetryMutationWithGateHeld(
        id: id,
        requiringFailedStatus: true
      )
      await operationGate.leave()
      await startLiveMutationDeliveryIfNeeded()
      return mutation
    } catch {
      await operationGate.leave()
      throw error
    }
  }

  private func activeMutationDispositionError(
    id: String,
    operation: String
  ) -> InstantError {
    InstantError(
      code: .validationFailed,
      operation: operation,
      localID: id,
      localMutationDisposition: .retainedForRetry,
      message: "The outbox mutation '\(id)' is awaiting a server-rejection disposition.",
      recovery: "Wait for the rejection handler to retain or discard the failed mutation."
    )
  }

  @discardableResult
  @concurrent
  public func drainPendingMutationsLocally(limit: Int? = nil) async throws -> [PendingMutation] {
    if let limit, limit < 0 {
      throw validationFailed(
        operation: "drain outbox",
        message: "Drain limit must be greater than or equal to 0.",
        recovery: "Pass a non-negative --limit value, or omit --limit to drain every pending mutation."
      )
    }

    await enterOperationGate()
    do {
      for _ in 0..<5 {
        recordActorHop(.persistence)
        let state = try await loadStateWithDurableOutboxSynchronizingStore()
        let update = InstantOutbox.confirmingPending(limit: limit, in: state.snapshot.outbox)
        guard !update.confirmed.isEmpty else {
          recordActorHop(.outbox)
          await outbox.replace(with: state.snapshot.outbox)
          await leaveOperationGate()
          return []
        }
        recordActorHop(.persistence)
        let didSave = try await persistence.saveOutbox(
          update.mutations,
          replacing: state.snapshot.outbox,
          expectedOutboxRevision: state.outboxRevision
        )
        if didSave {
          recordActorHop(.outbox)
          await outbox.replace(with: update.mutations)
          _ = try? await publishConnectionStatusWithGateHeld()
          for mutation in update.confirmed {
            await publishMutationLifecycle(mutation)
          }
          await leaveOperationGate()
          return update.confirmed
        }
      }

      throw outboxChangedDuringDrain()
    } catch {
      await leaveOperationGate()
      throw error
    }
  }

  @concurrent
  public func localID(named name: String) async throws -> String {
    try await persistence.localID(named: name, makeID: configuration.makeID)
  }

  @concurrent
  public func localIDs() async throws -> [InstantLocalID] {
    try await persistence.loadLocalIDs()
  }

  /// Stable Instant client id for this device + app install.
  ///
  /// Upstream: Instant TS `Reactor.getLocalId` / `db.getLocalId(name)` with a
  /// reserved name (``InstantClientID/name``). Local store only (not network
  /// latency — the `async` is actor isolation on SQLite persistence). Not the
  /// live websocket `session-id`.
  ///
  /// Caches into ``InstantClientID/current`` for **synchronous** product reads
  /// after the first resolve (bootstrap / auth setup).
  @concurrent
  public func clientID() async throws -> String {
    let id = try await localID(named: InstantClientID.name)
    InstantClientID.prepareCurrent(id)
    return id
  }

  private func saveAuthSession(_ session: InstantAuthSession) async throws {
    await operationGate.enter()
    do {
      try await persistAuthSessionWithGateHeld(session)
      await operationGate.leave()
      recordPersistedAuthSession(session)
    } catch {
      await operationGate.leave()
      InstantDiagnostics.shared.record(
        error: error,
        subsystem: "instant-swift-data-core",
        category: "auth",
        event: "auth-session.persistence-failed",
        message: "Failed to persist an Instant auth session.",
        metadata: [
          "appID": session.appID,
          "userID": session.userID,
          "isGuest": String(session.isGuest),
        ]
      )
      throw error
    }
    await reconnectAfterAuthChangeIfNeeded()
    _ = try? await syncUserCookieToEndpoint(session)
  }

  private func persistAuthSessionWithGateHeld(_ session: InstantAuthSession) async throws {
    try await persistence.saveAuthSession(session, key: authSessionKey)
    roomAuthUserID.set(session.userID)
    await authSessionObservers.yield(session)
    _ = try? await publishConnectionStatusWithGateHeld()
  }

  private func recordPersistedAuthSession(_ session: InstantAuthSession) {
    InstantDiagnostics.shared.record(
      .debug,
      subsystem: "instant-swift-data-core",
      category: "auth",
      event: "auth-session.persisted",
      message: "Persisted and published an Instant auth session.",
      metadata: [
        "appID": session.appID,
        "userID": session.userID,
        "isGuest": String(session.isGuest),
        "hasRefreshToken": String(session.refreshToken?.isEmpty == false),
      ]
    )
  }

  private func outboxMutationNotFound(id: String) -> InstantError {
    InstantError(
      code: .validationFailed,
      operation: "update outbox mutation",
      localID: id,
      message: "No pending or historical outbox mutation exists for id '\(id)'.",
      recovery: "Run 'instant-swift-data outbox inspect' to list known mutation ids."
    )
  }

  private func unknownOptimisticOverlayState(id: String, operation: String) -> InstantError {
    InstantSynchronizationBlocker(
      reason: .unknownOptimisticEffectReceipt,
      firstMutationID: id,
      blockedMutationCount: 1
    ).error(operation: operation)
  }

  private func outboxChangedDuringStatusUpdate(id: String) -> InstantError {
    InstantError(
      code: .persistenceFailed,
      operation: "update outbox mutation",
      localID: id,
      message: "The local outbox changed repeatedly while updating mutation '\(id)'.",
      recovery: "Retry the outbox update after inspecting the current outbox."
    )
  }

  private func outboxChangedDuringLifecycleObservation(id: String) -> InstantError {
    InstantError(
      code: .persistenceFailed,
      operation: "observe mutation lifecycle",
      localID: id,
      message: "The local outbox changed repeatedly while reading mutation '\(id)'.",
      recovery: "Retry lifecycle observation after inspecting the current outbox."
    )
  }

  private func outboxChangedDuringInspection() -> InstantError {
    InstantError(
      code: .persistenceFailed,
      operation: "inspect outbox mutations",
      message: "The local outbox changed repeatedly while reconstructing durable mutations.",
      recovery: "Retry inspection after the current outbox write completes."
    )
  }

  private func outboxChangedDuringDrain() -> InstantError {
    InstantError(
      code: .persistenceFailed,
      operation: "drain outbox",
      message: "The local outbox changed repeatedly while draining pending mutations.",
      recovery: "Retry the drain after inspecting the current outbox."
    )
  }

  private func outboxChangedDuringTransportHydration() -> InstantError {
    InstantError(
      code: .persistenceFailed,
      operation: "prepare outbox transport",
      message: "The local outbox changed repeatedly while reconstructing durable mutations.",
      recovery: "Retry delivery after inspecting the current outbox."
    )
  }

  private func transactionChangedDuringPersistence(id: String) -> InstantError {
    InstantError(
      code: .persistenceFailed,
      operation: "persist transaction",
      localID: id,
      message: "The local store changed repeatedly while persisting transaction '\(id)'.",
      recovery: "Retry the transaction after reloading the local cache."
    )
  }

  private func serverTransactionChangedDuringPersistence(id: String) -> InstantError {
    InstantError(
      code: .persistenceFailed,
      operation: "apply server transaction",
      localID: id,
      message: "The local store changed repeatedly while applying server transaction '\(id)'.",
      recovery: "Retry after reloading the local cache."
    )
  }

  private func persistenceChangedDuringMigration(name: String) -> InstantError {
    InstantError(
      code: .persistenceFailed,
      operation: "migrate local persistence",
      localID: name,
      message: "The local store changed repeatedly while applying migration '\(name)'.",
      recovery: "Retry after reloading the local cache."
    )
  }

  private func validationFailed(
    operation: String,
    namespace: String? = nil,
    path: String? = nil,
    localID: String? = nil,
    message: String,
    recovery: String
  ) -> InstantError {
    InstantError(
      code: .validationFailed,
      operation: operation,
      namespace: namespace,
      path: path,
      localID: localID,
      message: message,
      recovery: recovery
    )
  }

  private func authValidationFailed(
    operation: String,
    message: String,
    recovery: String
  ) -> InstantError {
    InstantError(
      code: .authFailed,
      operation: operation,
      message: message,
      recovery: recovery
    )
  }

  private func endpointComponents(path pathComponents: [String]) throws -> URLComponents {
    guard InstantRuntimeConfiguration.isValidAPIURI(configuration.apiURI) else {
      throw Self.endpointValidationFailed(
        name: "apiURI",
        requirement: "an absolute http or https URL with a host and no query or fragment"
      )
    }
    var url = configuration.apiURI
    for pathComponent in pathComponents {
      url.appendPathComponent(pathComponent)
    }
    guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
      throw endpointFailed(operation: "create Instant endpoint URL")
    }
    return components
  }

  private func endpointFailed(operation: String) -> InstantError {
    InstantError(
      code: .implementationFailed,
      operation: operation,
      message: "The Instant endpoint URL could not be constructed.",
      recovery: "Check the configured apiURI and appID before retrying."
    )
  }

  private func shareNotFound(operation: String, localID: String) -> InstantError {
    validationFailed(
      operation: operation,
      localID: localID,
      message: "Share '\(localID)' was not found or has been revoked.",
      recovery: "Check the share id or token, then create a new share if needed."
    )
  }

  private func streamNotFound(
    operation: String,
    localID: String,
    recovery: String
  ) -> InstantError {
    validationFailed(
      operation: operation,
      localID: localID,
      message: "Stream '\(localID)' was not found.",
      recovery: recovery
    )
  }

  private func validateStreamByteOffset(
    _ byteOffset: Int64?,
    operation: String
  ) throws {
    if let byteOffset, byteOffset < 0 {
      throw validationFailed(
        operation: operation,
        message: "Stream byte offset must be greater than or equal to 0.",
        recovery: "Pass a non-negative byte offset, or omit it to start at the beginning."
      )
    }
  }

  private func shareMembershipNotFound(
    operation: String,
    shareID: String,
    userID: String
  ) -> InstantError {
    validationFailed(
      operation: operation,
      localID: userID,
      message: "User '\(userID)' is not an active member of share '\(shareID)'.",
      recovery: "Have the user accept the share token before updating their role."
    )
  }

  private func sharePermissionRejected(snapshot: InstantShareSnapshot, userID: String) -> InstantError {
    InstantError(
      code: .permissionRejected,
      operation: "revoke share",
      localID: snapshot.share.id,
      message:
        "User '\(userID)' cannot revoke share '\(snapshot.share.id)' owned by '\(snapshot.share.ownerUserID)'.",
      recovery: "Sign in as the share owner before revoking it."
    )
  }

  private func shareRolePermissionRejected(
    snapshot: InstantShareSnapshot,
    userID: String
  ) -> InstantError {
    let message =
      "User '\(userID)' cannot update roles for share '\(snapshot.share.id)' owned by '\(snapshot.share.ownerUserID)'."
    return InstantError(
      code: .permissionRejected,
      operation: "update share role",
      localID: snapshot.share.id,
      message: message,
      recovery: "Sign in as the share owner before updating member roles."
    )
  }

  private func duplicateShareRejected(snapshot: InstantShareSnapshot) -> InstantError {
    let root = "\(snapshot.share.rootNamespace)/\(snapshot.share.rootID)"
    return validationFailed(
      operation: "create share",
      namespace: snapshot.share.rootNamespace,
      localID: snapshot.share.rootID,
      message:
        "Shared root '\(root)' already has active share '\(snapshot.share.id)'.",
      recovery: "Use the existing share token, or revoke the current share before creating another one."
    )
  }

  private func shareRootOwnershipPermissionRejected(
    snapshot: InstantShareSnapshot,
    userID: String
  ) -> InstantError {
    let root = "\(snapshot.share.rootNamespace)/\(snapshot.share.rootID)"
    let message =
      "User '\(userID)' cannot create a share for shared root '\(root)' owned by '\(snapshot.share.ownerUserID)'."
    return InstantError(
      code: .permissionRejected,
      operation: "create share",
      namespace: snapshot.share.rootNamespace,
      localID: snapshot.share.rootID,
      message: message,
      recovery: "Sign in as the share owner, or ask the owner to manage the existing share."
    )
  }

  private func sharedRootWritePermissionRejected(
    snapshot: InstantShareSnapshot,
    userID: String?
  ) -> InstantError {
    let root = "\(snapshot.share.rootNamespace)/\(snapshot.share.rootID)"
    let role = userID.flatMap { userID in
      snapshot.memberships.first { $0.userID == userID }?.role.rawValue
    }
    let message: String
    if let userID {
      if let role {
        message =
          "User '\(userID)' has \(role) access to shared root '\(root)' and cannot write it."
      } else {
        message =
          "User '\(userID)' is not a member of share '\(snapshot.share.id)' for shared root '\(root)'."
      }
    } else {
      message = "Shared root '\(root)' requires a signed-in owner or writer before it can be written."
    }

    return InstantError(
      code: .permissionRejected,
      operation: "write shared root",
      namespace: snapshot.share.rootNamespace,
      localID: snapshot.share.rootID,
      message: message,
      recovery: "Sign in as the share owner or a writer before mutating the shared record."
    )
  }

  private func normalizedEmail(_ email: String, operation: String) throws -> String {
    let email = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    guard email.contains("@"), email.contains(".") else {
      throw authValidationFailed(
        operation: operation,
        message: "Email address '\(email)' is not valid.",
        recovery: "Pass an email address such as user@example.com."
      )
    }
    return email
  }

  private func resolvedRoomUserID(_ userID: String?, operation: String) async throws -> String {
    if let userID = userID?.trimmingCharacters(in: .whitespacesAndNewlines), !userID.isEmpty {
      return userID
    }
    // The signed-in user from memory: a presence publish must not wait for the persistence actor, which commits and
    // server applies keep busy (#461). The first call after launch reads the stored session once.
    let signedInUserID: String?
    if let known = roomAuthUserID.known {
      signedInUserID = known
    } else {
      signedInUserID = try await persistence.loadAuthSession(key: authSessionKey)?.userID
      roomAuthUserID.setIfUnknown(signedInUserID)
    }
    if let signedInUserID {
      return signedInUserID
    }
    throw authValidationFailed(
      operation: operation,
      message: "Room operations require a signed-in user.",
      recovery: "Run 'instant-swift-data auth guest' first, or pass --user-id <id>."
    )
  }

  private func resolvedFileUserID(operation: String) async throws -> String {
    try await resolvedAuthenticatedUserID(operation: operation, noun: "File")
  }

  private func resolvedAuthenticatedUserID(operation: String, noun: String) async throws -> String {
    if let session = try await persistence.loadAuthSession(key: authSessionKey) {
      return session.userID
    }
    throw authValidationFailed(
      operation: operation,
      message: "\(noun) operations require a signed-in user.",
      recovery: "Run 'instant-swift-data auth guest' first."
    )
  }

  private func resolvedFileName(
    _ rawName: String?,
    sourceURL: URL,
    operation: String
  ) throws -> String {
    let name = rawName?.trimmingCharacters(in: .whitespacesAndNewlines)
      ?? sourceURL.lastPathComponent.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !name.isEmpty else {
      throw validationFailed(
        operation: operation,
        message: "File name must not be empty.",
        recovery: "Pass --name <name>, or upload a file path with a non-empty last path component."
      )
    }
    return name
  }

  private func validatedRoom(
    _ room: InstantRoomHandle,
    operation: String
  ) throws -> InstantRoomHandle {
    InstantRoomHandle(
      type: try validatedNonEmpty(
        room.type,
        label: "Room type",
        operation: operation,
        recovery: "Pass a room type, such as 'chat'."
      ),
      id: try validatedNonEmpty(
        room.id,
        label: "Room id",
        operation: operation,
        recovery: "Pass a room id, such as 'lobby'."
      )
    )
  }

  private func validatedNonEmpty(
    _ value: String,
    label: String,
    operation: String,
    recovery: String
  ) throws -> String {
    let value = value.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !value.isEmpty else {
      throw validationFailed(
        operation: operation,
        message: "\(label) must not be empty.",
        recovery: recovery
      )
    }
    return value
  }

  private func queryCacheChangedDuringMaterialization(_ plan: InstantQueryPlan) -> InstantError {
    InstantError(
      code: .persistenceFailed,
      operation: "cache query result",
      message: "The local SQLite store changed repeatedly while materializing query '\(plan.id)'.",
      recovery: "Retry the query, or reduce concurrent writes against the same local cache."
    )
  }

  private var authSessionKey: String {
    "auth:\(configuration.appID)"
  }

  private func magicCodeChallengeKey(email: String) -> String {
    "auth.magic_code:\(configuration.appID):\(email)"
  }

  private var processedTransactionIDMetadataKey: String {
    "sync.processed_transaction_id:\(configuration.appID)"
  }

  private var connectionStateMetadataKey: String {
    "connection.state:\(configuration.appID)"
  }

  private var connectionLastErrorMetadataKey: String {
    "connection.last_error:\(configuration.appID)"
  }

  /// The stored `.errored`'s failure as JSON, with when it began (#2037).
  private var connectionFailureMetadataKey: String {
    "connection.failure:\(configuration.appID)"
  }

  private var appScopedCookieSyncLastUpdatedMetadataKey: String {
    "\(Self.cookieSyncLastUpdatedMetadataKey):\(configuration.appID)"
  }

  private func roomPresenceObservationKey(_ room: InstantRoomHandle) -> InstantRoomPresenceObservationKey {
    InstantRoomPresenceObservationKey(appID: configuration.appID, room: room)
  }

  private func roomTopicObservationKey(
    room: InstantRoomHandle,
    topic: String
  ) -> InstantRoomTopicObservationKey {
    InstantRoomTopicObservationKey(
      appID: configuration.appID,
      room: room,
      topic: topic
    )
  }

  private var storedFilesObservationKey: InstantStoredFilesObservationKey {
    InstantStoredFilesObservationKey(appID: configuration.appID)
  }

  private func streamChunksObservationKey(streamID: String) -> InstantStreamChunksObservationKey {
    InstantStreamChunksObservationKey(appID: configuration.appID, streamID: streamID)
  }

  private func streamContentObservationKey(streamID: String) -> InstantStreamContentObservationKey {
    InstantStreamContentObservationKey(
      appID: configuration.appID,
      selector: .streamID(streamID)
    )
  }

  private func streamContentObservationKey(clientID: String) -> InstantStreamContentObservationKey {
    InstantStreamContentObservationKey(
      appID: configuration.appID,
      selector: .clientID(clientID)
    )
  }

  private func sharesObservationKey(userID: String) -> InstantSharesObservationKey {
    InstantSharesObservationKey(appID: configuration.appID, userID: userID)
  }

  /// Tells the observations of a stream about one write. Each extends the read it last received with the change, as
  /// upstream `Stream.ts` hands a reader only the new bytes, so an append costs its own bytes, not a read of the whole
  /// stream. Only an observation with no read yet, or one whose read does not line up with the change, reads the
  /// stored stream.
  private func publishStreamContent(_ change: InstantStreamContentChange) async throws {
    let metadata = change.metadata
    let keys = [
      streamContentObservationKey(streamID: metadata.id),
      streamContentObservationKey(clientID: metadata.clientID),
    ]
    for key in keys {
      let unextended = await streamContentObservers.publish(change, for: key)
      for byteOffset in unextended.sorted() {
        if let read = try await persistence.loadStreamContent(
          appID: configuration.appID,
          streamID: metadata.id,
          byteOffset: byteOffset
        ) {
          await streamContentObservers.publish(read, for: key, byteOffset: byteOffset)
        }
      }
    }
  }

  private func publishShares(for userID: String) async throws {
    let snapshots = try await persistence.loadShareSnapshots(
      appID: configuration.appID,
      userID: userID
    )
    await sharesObservers.publish(snapshots, for: sharesObservationKey(userID: userID))
  }

  private static func emptyObservation(_ plan: InstantQueryPlan) -> AsyncStream<InstantQueryEmission> {
    AsyncStream<InstantQueryEmission> { continuation in
      continuation.yield(InstantQueryEmission(queryID: plan.id, sequence: 0, values: []))
      continuation.finish()
    }
  }

  private func recordActorHop(_ boundary: InstantActorHopBoundary) {
    configuration.actorHopRecorder?.record(boundary)
  }

  /// One persistence turn for several synchronous `SQLitePersistenceStore` calls, recorded as one hop (#403). See
  /// ``SQLitePersistenceStore/run(_:)``: nothing else runs on the store between the calls inside `body`.
  private func withPersistence<Result: Sendable>(
    _ body: @Sendable (isolated SQLitePersistenceStore) throws -> Result
  ) async rethrows -> Result {
    recordActorHop(.persistence)
    return try await persistence.run(body)
  }

  /// Takes the operation gate. A local write or a read a caller awaits passes `.interactive`, and work no caller
  /// waits on passes `.background`, so a transcript write goes ahead of a queued server catch-up (freeze-185 item 2).
  ///
  /// `operation` defaults to the caller's own function so a stalled gate names
  /// the function that is actually holding it rather than this wrapper.
  ///
  /// `writes` names what the caller writes before its store commit, as `AsyncSerialGate.markHolderWrites(_:)` does:
  /// empty for no store facts, nil (the default) for any. A hydration that read without the gate waits only for a
  /// holder that may be writing what it read (#1006, #1133).
  private func enterOperationGate(
    operation: String = #function,
    priority: AsyncSerialGate.Priority = .standard,
    writes: Set<String>? = nil
  ) async {
    recordActorHop(.operationGate)
    await operationGate.enter(operation: operation, priority: priority, writes: writes)
  }

  /// Cancellation-aware variant for callers that already throw. A caller that
  /// throws here never acquired the gate and must not leave it.
  private func enterOperationGateUnlessCancelled(
    operation: String = #function,
    priority: AsyncSerialGate.Priority = .standard,
    writes: Set<String>? = nil
  ) async throws {
    recordActorHop(.operationGate)
    try await operationGate.enterUnlessCancelled(operation: operation, priority: priority, writes: writes)
  }

  private func leaveOperationGate() async {
    recordActorHop(.operationGate)
    await operationGate.leave()
  }

  private func enterMutationFlushGateUnlessCancelled(
    operation: String = #function
  ) async throws {
    recordActorHop(.mutationFlushGate)
    try await mutationFlushGate.enterUnlessCancelled(operation: operation)
  }

  private func leaveMutationFlushGate() async {
    recordActorHop(.mutationFlushGate)
    await mutationFlushGate.leave()
  }
}

/// The SQLite half of ``InstantConnectionStatus``, read in one persistence turn (#403).
private struct InstantConnectionStatusInputs: Sendable {
  var pendingMutationCount: Int
  var session: InstantAuthSession?
  var processedTransactionID: String?
  var storedState: InstantConnectionState
  var lastErrorMessage: String?
  var synchronizationBlocker: InstantSynchronizationBlocker?
  /// The failure the stored `.errored` stands for, with when it began (#2037).
  var connectionFailure: InstantConnectionFailure? = nil
}

/// The metadata keys a connection status reads, captured so a persistence turn can use them.
private struct InstantConnectionStatusKeys: Sendable {
  var authSession: String
  var processedTransactionID: String
  var connectionState: String
  var connectionLastError: String
  var connectionFailure: String
}

/// What one transact attempt read from SQLite before preparing its write, in one persistence turn (#403).
private struct InstantLocalWriteReads: Sendable {
  var load: InstantPersistenceStateLoad
  /// `nil` when the transaction has no operations, so nothing after the state was read.
  var checks: Checks?

  /// Each check is `nil` when an earlier one already decided the attempt, so the turn stopped before it.
  struct Checks: Sendable {
    var hasActiveShares: Bool
    /// The outbox row with the transaction's id, if any; `nil` when the revisions moved.
    var sameIDMutations: [PendingMutation]?
    var aliasReplay: InstantOutboxAliasReplayLoad?
    var creationCursor: (
      matchesRevision: Bool,
      timestamp: InstantTimestamp?,
      tail: InstantOutboxDeliveryPosition?
    )?
    /// Read only for an eligible newcomer while no server refresh prepares off the operation gate.
    var immediateTail: InstantOutboxImmediateTailRead?
  }
}

/// The claim a local write's save may make for delivery (#653), and the live session generation it is made for.
private struct InstantClaimAtSaveRequest: Sendable {
  var claim: InstantAutomaticOutboxClaimRequest
  var sessionGeneration: Int
}

/// A local write's save and the connection status read after it, in one persistence turn (#403).
private struct InstantLocalWriteSave: Sendable {
  var didSave: Bool
  /// `nil` when the save lost its revision race, or when the status read failed.
  var connectionStatus: InstantConnectionStatusInputs?
  /// The one-write window the save claimed for delivery (#653), when it was asked to and could.
  var claim: InstantAutomaticOutboxClaimWindow?
}

private extension InstantStoreMutationResult {
  func serverApplicationResult(
    processedTransactionID: String,
    pendingMutations: [PendingMutation]
  ) -> InstantServerTransactionApplicationResult {
    InstantServerTransactionApplicationResult(
      mutation: self,
      syncState: InstantSyncState(processedTransactionID: processedTransactionID),
      pendingMutationCount: pendingMutations.filter { $0.status == .pending }.count
    )
  }
}

private extension InstantEntitySnapshot {
  func stringValue(for field: String) -> String? {
    guard case let .string(value) = values[field]?.first else { return nil }
    return value
  }
}

private extension InstantTripleOperation {
  var localWriteTransactionIDs: [String] {
    switch self {
    case let .merge(triple), let .insert(triple), let .retract(triple):
      return [triple.txID]

    case let .mergeByLookup(_, _, _, txID, _),
      let .insertByLookup(_, _, _, txID, _),
      let .retractByLookup(_, _, _, txID, _):
      return [txID]

    case .requireEntityMissing, .requireEntityMissingByLookup,
      .requireEntityExists, .requireEntityExistsByLookup,
      .requireTripleExists,
      .deleteEntity, .deleteEntityInNamespace, .deleteEntityByLookup,
      .ruleParams, .ruleParamsByLookup:
      return []
    }
  }

  var isRebasedLocalWrite: Bool {
    switch self {
    case .merge, .mergeByLookup, .insert, .insertByLookup, .retract, .retractByLookup,
      .deleteEntity, .deleteEntityInNamespace, .deleteEntityByLookup:
      return true

    case .requireEntityMissing, .requireEntityMissingByLookup,
      .requireEntityExists, .requireEntityExistsByLookup,
      .requireTripleExists,
      .ruleParams, .ruleParamsByLookup:
      return false
    }
  }

  func rebased(at timestamp: InstantTimestamp) -> Self {
    switch self {
    case var .merge(triple):
      triple.txTime = timestamp
      return .merge(triple)

    case let .mergeByLookup(entity, attributeID, value, txID, _):
      return .mergeByLookup(
        entity: entity,
        attributeID: attributeID,
        value: value,
        txID: txID,
        txTime: timestamp
      )

    case var .insert(triple):
      triple.txTime = timestamp
      return .insert(triple)

    case let .insertByLookup(entity, attributeID, value, txID, _):
      return .insertByLookup(
        entity: entity,
        attributeID: attributeID,
        value: value,
        txID: txID,
        txTime: timestamp
      )

    case var .retract(triple):
      triple.txTime = timestamp
      return .retract(triple)

    case let .retractByLookup(entity, attributeID, value, txID, _):
      return .retractByLookup(
        entity: entity,
        attributeID: attributeID,
        value: value,
        txID: txID,
        txTime: timestamp
      )

    case .deleteEntity, .deleteEntityInNamespace, .deleteEntityByLookup:
      return self

    case .requireEntityMissing, .requireEntityMissingByLookup,
      .requireEntityExists, .requireEntityExistsByLookup,
      .requireTripleExists,
      .ruleParams, .ruleParamsByLookup:
      return self
    }
  }
}

private extension String {
  var nilIfEmpty: String? {
    isEmpty ? nil : self
  }
}

/// One-shot queries that ended on this runtime, so the answer of one that lands after it ended is dropped (#654, #932).
///
/// Bounded to the newest 256: a query that ended earlier than that has its late answer applied, as every late answer
/// was before.
/// The live queries whose registration is under way, one at a time per key (#1131). A registration loads its query's
/// closed result back in several operation-gate holds before it records itself with the live session, so meanwhile the
/// prune keeps that result (it is no open query's yet), and a second observer of the same query waits for the first
/// one's registration instead of answering from a half-loaded result.
///
/// A lock, not an actor: the prune reads the keys while it holds the operation gate, without a hop, and a lease is given
/// back in the same synchronous step as the registration it covers. Each critical section is a dictionary access, the
/// "tiny, local isolation domain" a lock is for (Point-Free ep358 at 4:01).
final class InstantLiveQueryRegistrations: Sendable {
  struct Lease: Sendable {
    fileprivate let key: String
    fileprivate let id: UInt64
  }

  private struct State: Sendable {
    var lastID: UInt64 = 0
    var holders: [String: (id: UInt64, waiters: [CheckedContinuation<Void, Never>])] = [:]
  }

  private let state = OSAllocatedUnfairLock(initialState: State())

  /// Takes `key`'s lease, first waiting for another registration of the same key to give it back. A wait is bounded by
  /// that registration's reload and its gate holds, and is not cancelled with its caller.
  func begin(_ key: String) async -> Lease {
    while true {
      let lease: Lease? = state.withLock { state in
        guard state.holders[key] == nil else { return nil }
        state.lastID &+= 1
        state.holders[key] = (state.lastID, [])
        return Lease(key: key, id: state.lastID)
      }
      if let lease { return lease }
      await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
        let resumesNow = state.withLock { state -> Bool in
          guard state.holders[key] != nil else { return true }
          state.holders[key]?.waiters.append(continuation)
          return false
        }
        if resumesNow { continuation.resume() }
      }
    }
  }

  /// Gives `lease` back, once: a later call, or one after the key went to another lease, does nothing.
  func end(_ lease: Lease) {
    let waiters = state.withLock { state -> [CheckedContinuation<Void, Never>] in
      guard state.holders[lease.key]?.id == lease.id else { return [] }
      return state.holders.removeValue(forKey: lease.key)?.waiters ?? []
    }
    for waiter in waiters { waiter.resume() }
  }

  /// The keys whose registration is under way.
  var keys: Set<String> { state.withLock { Set($0.holders.keys) } }
}

actor InstantEndedOneShotQueries {
  private var order: [String] = []
  private var keys: Set<String> = []

  func insert(_ key: String) {
    guard keys.insert(key).inserted else { return }
    order.append(key)
    if order.count > 256 { keys.remove(order.removeFirst()) }
  }

  func contains(_ key: String) -> Bool {
    keys.contains(key)
  }
}

/// How a live session's socket was asked to reach the network, for its route watcher (#1237).
struct InstantLiveRouteOpening: Sendable {
  var asksForNonexpensiveRoute: Bool
  var mark: InstantNetworkRouteMark
  var monitor: InstantNetworkPathMonitor
  var networkPath: InstantNetworkPath
  var websocketURI: URL

  /// The port a probe of the socket's host connects to: the URI's, or the scheme's default.
  var probePort: Int {
    websocketURI.port ?? (["ws", "http"].contains(websocketURI.scheme?.lowercased() ?? "") ? 80 : 443)
  }
}

/// Why the live socket moves to a route that is not expensive (#1237).
enum InstantLiveRouteMoveReason: String, Sendable {
  /// The path changed to one with a route that is not expensive after the socket opened.
  case pathChanged = "path-changed"
  /// A request that asked for a route that is not expensive went through after one had failed.
  case routeRecovered = "route-recovered"
  /// A probe of the socket's host on a route that is not expensive answered after the backoff.
  case probeAnswered = "probe-answered"

  var logDescription: String {
    switch self {
    case .pathChanged: "the path changed to one that is not expensive"
    case .routeRecovered: "a request on a route that is not expensive went through again"
    case .probeAnswered: "a probe on a route that is not expensive answered"
    }
  }
}

/// One socket's route watcher (#1237): moves a socket that may be on an expensive network to a route that is not
/// expensive, once there is evidence one works: the path became one (a path change), a request that asked for one went
/// through after a failure (a recovery), or a probe answered after the backoff. Upstream `Reactor.js` starts a new
/// socket on every change to online, and `_startSocket` closes an open previous transport. On one device Wi-Fi Assist
/// put the socket on cellular while Wi-Fi stayed the path, and the system's "Better alternate path available" reached no
/// handler; the socket stayed on cellular for 57 minutes. Never more than one move a minute.
struct InstantLiveRouteWatch: Sendable {
  /// The shortest time between two moves of the live socket.
  static let moveInterval: Duration = .seconds(60)

  let route: InstantLiveRouteOpening
  let sessionID: String?
  let liveSession: InstantRuntimeLiveSession
  let lastMove: OSAllocatedUnfairLock<ContinuousClock.Instant?>
  let now: @Sendable () -> ContinuousClock.Instant
  let sleep: @Sendable (UInt64) async throws -> Void
  let move: @Sendable (InstantLiveRouteMoveReason, InstantNetworkRouteMark, InstantNetworkRouteMark) async -> Void

  func run() async {
    let monitor = route.monitor
    while !Task.isCancelled {
      guard let sessionID, await liveSession.currentSessionID == sessionID else { return }
      let changes = monitor.routeChangeCount
      let mark = monitor.routeMark
      var reason: InstantLiveRouteMoveReason?
      if mark.path.hasNonexpensiveRoute {
        if mark.generation != route.mark.generation {
          reason = .pathChanged
        } else if mark.recoveries != route.mark.recoveries {
          reason = .routeRecovered
        }
      }
      if reason == nil, mark.path.hasNonexpensiveRoute, let probe = route.networkPath.probe {
        // Nothing has shown that a route that is not expensive works: check one when the backoff ends.
        let wait = monitor.refusalEndsAt.map { now().duration(to: $0) } ?? .zero
        if wait > .zero {
          do {
            try await sleepOrRouteChange(wait, after: changes, monitor: monitor)
          } catch {
            return
          }
          continue
        }
        guard let host = route.websocketURI.host else { return }
        if await probe(host, route.probePort) {
          monitor.recordNonexpensiveRouteSucceeded()
          reason = .probeAnswered
        } else {
          monitor.recordNonexpensiveRouteRefused(now: now())
          InstantNetworkRouteMeter.shared.recordRefusal()
          continue
        }
      }
      guard let reason else {
        do {
          try await monitor.waitForRouteChange(after: changes)
        } catch {
          return
        }
        continue
      }
      // At most one move a minute.
      if let last = lastMove.withLock({ $0 }) {
        let wait = Self.moveInterval - last.duration(to: now())
        if wait > .zero {
          do {
            try await sleep(Self.milliseconds(wait))
          } catch {
            return
          }
          continue
        }
      }
      guard await liveSession.currentSessionID == sessionID else { return }
      await move(reason, route.mark, monitor.routeMark)
      return
    }
  }

  /// Waits out `duration` with the route sleep, or until the path's route changes, whichever comes first.
  private func sleepOrRouteChange(
    _ duration: Duration,
    after changes: UInt64,
    monitor: InstantNetworkPathMonitor
  ) async throws {
    let milliseconds = Self.milliseconds(duration)
    let sleep = sleep
    try await withThrowingTaskGroup(of: Void.self) { group in
      group.addTask { try await sleep(milliseconds) }
      group.addTask { try await monitor.waitForRouteChange(after: changes) }
      defer { group.cancelAll() }
      _ = try await group.next()
    }
  }

  /// A positive duration in whole milliseconds, rounded up, for the injectable sleeps.
  static func milliseconds(_ duration: Duration) -> UInt64 {
    let (seconds, attoseconds) = duration.components
    guard seconds > 0 || attoseconds > 0 else { return 0 }
    let milliseconds = Double(seconds) * 1_000 + Double(attoseconds) / 1e15
    return UInt64(milliseconds.rounded(.up))
  }
}
