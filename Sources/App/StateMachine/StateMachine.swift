import Foundation
import os

/// Generic typed finite state machine.
/// States and events are value types; transitions are declared up-front.
/// Side-effects run after every successful transition.
///
/// ```swift
/// enum AuthState: Hashable { case loggedOut, loggingIn, loggedIn, error }
/// enum AuthEvent: Hashable { case login, success, failure, logout }
///
/// let machine = StateMachine<AuthState, AuthEvent>(
///     initial: .loggedOut,
///     transitions: [
///         (.loggedOut, .login,   .loggingIn),
///         (.loggingIn, .success, .loggedIn),
///         (.loggingIn, .failure, .error),
///         (.loggedIn,  .logout,  .loggedOut),
///         (.error,     .login,   .loggingIn),
///     ]
/// )
///
/// let changed = await machine.send(.login)   // true — moved to .loggingIn
/// let state   = await machine.state          // .loggingIn
/// let can     = await machine.canSend(.logout) // false — not from .loggingIn
/// ```
actor StateMachine<State: Hashable & Sendable, Event: Hashable & Sendable> {

    // MARK: - Types

    struct Transition: Sendable {
        let from: State
        let event: Event
        let to: State
    }

    typealias SideEffect = @Sendable (State, Event, State) async -> Void

    // MARK: - State

    private(set) var state: State
    private let transitions: [Transition]
    private var sideEffects: [SideEffect] = []

    // MARK: - Init

    init(
        initial: State,
        transitions: [(from: State, event: Event, to: State)]
    ) {
        self.state       = initial
        self.transitions = transitions.map { Transition(from: $0.from, event: $0.event, to: $0.to) }
    }

    // MARK: - Public API

    /// Register a side-effect invoked after every successful transition.
    func onTransition(_ effect: @escaping SideEffect) {
        sideEffects.append(effect)
    }

    /// Send an event.
    /// - Returns: `true` if a transition fired; `false` if the event is not valid in the current state.
    @discardableResult
    func send(_ event: Event) async -> Bool {
        guard let match = transitions.first(where: { $0.from == state && $0.event == event }) else {
            return false
        }
        let previous = state
        state = match.to
        for effect in sideEffects { await effect(previous, event, state) }
        return true
    }

    /// Returns `true` if the event would cause a transition from the current state.
    func canSend(_ event: Event) -> Bool {
        transitions.contains { $0.from == state && $0.event == event }
    }

    /// Returns all events that are valid from the current state.
    var availableEvents: [Event] {
        transitions.filter { $0.from == state }.map(\.event)
    }
}
