"""Agents for Fishing Trip (MALIS, Project 2).

This file is a skeleton. Write all your agents in it.

Do NOT modify the class LearningAgent nor the function sail(): they define how
every learning agent interacts with the simulator, and they are used to run
your agents during grading.

Planning (Part II)
------------------
A planner reads the model of the bay (bay.states(), bay.model(), see trip.py)
and computes the best action for every state. It does not sail.

    planner = BestPlan()
    planner.solve(bay)
    value, cells = bay.evaluate(planner.act)
    bay.show(cells)

Learning (Parts III and IV)
---------------------------
A learning agent only sails. For every day, sail(agent, bay) calls:

    action = agent.choose(state)                      at the first hour
    agent.update(state, action, reward, next_state, next_action, done)
                                                      after every hour

next_action is the action the agent has already chosen for the next hour, with
choose(next_state). It is None at the end of the day.

When done is True, the day is over: next_state is the end of the day (hour 12,
or the wreck in the stormy bay). It has no future, so it has no value: do not
look it up in your tables (they only have hours 0 to 11). An agent only learns
through update(). It must not use bay.model() or bay.average_catch.

Example
-------
    from trip import FishingTrip
    from agents import RandomAgent, sail

    bay = FishingTrip(team=TEAM)
    agent = RandomAgent(seed=0)
    totals = sail(agent, bay, days=100)               # catch of each day
"""
import numpy as np

from trip import HOURS, N_ACTIONS, SIZE

# ---------------------------------------------------------------------------
# Provided: do not modify
# ---------------------------------------------------------------------------


class LearningAgent:
    """Base class for the agents of Parts III and IV.

    Parameters
    ----------
    gamma : float
        Discount factor (1.0: no discount).
    seed : int or None
        Seed of the agent's own random generator, self.rng. Use self.rng for
        any random decision, so that results can be reproduced.

    self.day counts the days already sailed (sail() increases it). Use it, for
    instance, to make the exploration change over the days.
    """

    def __init__(self, gamma=1.0, seed=None):
        self.gamma = gamma
        self.rng = np.random.default_rng(seed)
        self.day = 0

    def choose(self, state):
        """Return the action for state (hour, x, y), an int between 0 and 4."""
        raise NotImplementedError

    def update(self, state, action, reward, next_state, next_action, done):
        """Called after every hour with what happened."""

    def greedy(self, state):
        """Best action for state according to what the agent learned, without
        exploration. Used to draw the learned route with bay.evaluate(agent.greedy)."""
        raise NotImplementedError


def sail(agent, bay, days):
    """Sail days days of bay with agent, which keeps learning from one day to the next.

    Returns a numpy array with the catch of each day (kg).
    """
    totals = np.zeros(days)
    for d in range(days):
        state = bay.reset()
        action = int(agent.choose(state))
        done = False
        while not done:
            next_state, reward, done = bay.step(action)
            next_action = None if done else int(agent.choose(next_state))
            agent.update(state, action, reward, next_state, next_action, done)
            state, action = next_state, next_action
        totals[d] = bay.total
        agent.day += 1
    return totals


# ---------------------------------------------------------------------------
# Provided example agent (baseline)
# ---------------------------------------------------------------------------


class RandomAgent(LearningAgent):
    """Chooses an action uniformly at random every hour. Learns nothing."""

    def choose(self, state):
        return int(self.rng.integers(N_ACTIONS))

    def greedy(self, state):
        return 4


# ---------------------------------------------------------------------------
# Your planner (Part II)
# ---------------------------------------------------------------------------


class BestPlan:
    """Task 5: the best plan, computed backwards from the last hour of the day.

    solve(bay) fills self.value and self.policy, two numpy arrays of shape
    (HOURS, SIZE, SIZE): for every state (hour, x, y), the best expected catch
    from that state to the end of the day, and the action that achieves it.

    bay.model(state, action) returns (next_state, reward, done). When done is
    True, the day is over after this action: nothing more can be caught, and
    next_state (hour 12) is not in the arrays.
    """

    def __init__(self):
        self.value = np.zeros((HOURS, SIZE, SIZE))
        self.policy = np.zeros((HOURS, SIZE, SIZE), dtype=int)

    def solve(self, bay):
        states = sorted(bay.states(), reverse=True)

        for state in states:
            returns = []

            for action in range(N_ACTIONS):
                next_state, reward, done = bay.model(state, action)

                if done:
                    value = reward
                else:
                    value = reward + self.value[next_state]

                returns.append(value)

            self.policy[state] = np.argmax(returns)
            self.value[state] = max(returns)

    def act(self, state):
        """Best action for state (hour, x, y)."""
        t, x, y = state
        return int(self.policy[t, x, y])


# ---------------------------------------------------------------------------
# Your learning agents (Parts III and IV)
# ---------------------------------------------------------------------------


class QLearningAgent(LearningAgent):
    """Q-learning agent.

    The agent stores a Q-table containing the estimated future catch
    for every state-action pair.

    epsilon: exploration probability.
    alpha: learning rate.
    initial_value: initial value of all Q-values.
    gamma: discount factor.
    """

    def __init__(self, gamma=1.0, epsilon=0.1, alpha=0.1, initial_value=0.0, seed=None):
        super().__init__(gamma=gamma, seed=seed)

        self.epsilon = epsilon
        self.alpha = alpha

        self.Q = np.full((HOURS, SIZE, SIZE, N_ACTIONS), initial_value, dtype=float)

    def choose(self, state):
        """Epsilon-greedy action selection."""

        t, x, y = state

        if self.rng.random() < self.epsilon:
            return int(self.rng.integers(N_ACTIONS))

        values = self.Q[t, x, y]
        best_actions = np.flatnonzero(values == values.max())

        return int(self.rng.choice(best_actions))

    def update(self, state, action, reward, next_state, next_action, done):
        """Update the Q-value using Q-learning."""

        t, x, y = state

        if done:
            target = reward
        else:
            nt, nx, ny = next_state
            target = reward + self.gamma * np.max(self.Q[nt, nx, ny])

        self.Q[t, x, y, action] += self.alpha * (target - self.Q[t, x, y, action])

    def greedy(self, state):
        """Return the best learned action without exploration."""

        t, x, y = state

        return int(np.argmax(self.Q[t, x, y]))

# Tasks 11 and 12 (optional): add your SARSA agent below, as a subclass of LearningAgent
# (or of your QLearningAgent, if you want to reuse its code).


class SARSAAgent(QLearningAgent):
    """Tasks 11 and 12: SARSA, written as a subclass of QLearningAgent.

    Memory, choice of the actions and parameters are the same as in
    QLearningAgent: a Q-table Q[hour, x, y, action], epsilon-greedy choices,
    step size alpha, initial value of the table, discount gamma.

    Only the update changes. After an hour (state, action, reward, next_state),
    Q-learning moves Q(state, action) towards

        reward + gamma * max_a Q(next_state, a)       (the best next action)

    while SARSA moves it towards

        reward + gamma * Q(next_state, next_action)   (the next action really chosen)

    next_action was chosen with exploration, so SARSA learns the value of the
    policy it really follows, random moves included (on-policy). Q-learning
    learns the value of the greedy policy, as if it would stop exploring
    (off-policy).

    decay : float or None
        None: epsilon stays fixed. Otherwise epsilon decreases over the days:
        epsilon / (1 + day / decay) (Task 12). A small decay makes it fall fast.
    """

    def __init__(self, gamma=1.0, epsilon=0.1, alpha=0.1, initial_value=0.0, decay=None, seed=None):
        super().__init__(gamma=gamma, epsilon=epsilon, alpha=alpha, initial_value=initial_value, seed=seed)
        self.epsilon0 = epsilon
        self.decay = decay

    def choose(self, state):
        if self.decay is not None:
            self.epsilon = self.epsilon0 / (1 + self.day / self.decay)
        return super().choose(state)

    def update(self, state, action, reward, next_state, next_action, done):
        """Update the Q-value using SARSA."""
        t, x, y = state
        if done:
            target = reward
        else:
            nt, nx, ny = next_state
            target = reward + self.gamma * self.Q[nt, nx, ny, next_action]
        self.Q[t, x, y, action] += self.alpha * (target - self.Q[t, x, y, action])


class DecayingQLearningAgent(QLearningAgent):
    """Task 12: QLearningAgent with an exploration that decreases over the days,
    epsilon / (1 + day / decay), exactly as in SARSAAgent. The update is the
    one of QLearningAgent."""

    def __init__(self, gamma=1.0, epsilon=0.1, alpha=0.1, initial_value=0.0, decay=1000, seed=None):
        super().__init__(gamma=gamma, epsilon=epsilon, alpha=alpha, initial_value=initial_value, seed=seed)
        self.epsilon0 = epsilon
        self.decay = decay

    def choose(self, state):
        self.epsilon = self.epsilon0 / (1 + self.day / self.decay)
        return super().choose(state)
