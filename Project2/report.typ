#set page(paper: "a4", margin: 2.5cm)
#set text(font: "New Computer Modern", size: 11pt)
#set par(justify: true)

#show figure: set block(breakable: true)
#set figure.caption(separator: [ --- ])

#let fig(img, caption: none, label: none, width: 80%) = {
  figure(
    image(img, width: width),
    caption: caption,
  )
  if label != none {
    label
  }
}

#align(center)[
  #text(size: 18pt, weight: "bold")[MALIS Project 2: Reinforcement Learning
  and Decision Processes ]
  #v(0.25em)
    #text(size: 11pt)[
      *Group 30*: Kaisa Gurine Antonsen, Synne Vineshaugen Raad, Fayad Toukourou
    ]
]

= Part I: The game as a decision process 
=== Task 2
Initially, our strategy was to stay relatively close to the harbor to minimize travelling time and avoid towing penalties. Through repeated gameplay, we observed that the expected catch at each fishing spot varied throughout the day. Spot 3 generally provided good catches during the morning, so we initially fished there until approximately 12:00 before moving to Spot 0. We reserved the final two hours to return to the harbor. Over the first 32 days, we achieved an average net catch of 24.6 kg.

After further experimentation, we adjusted our strategy by moving to Spot 2 around midday instead of Spot 0. We also became more willing to accept towing penalties when the expected additional catch justified the cost. On day 44, this strategy resulted in a gross catch of 55.3 kg and a net catch of 45.3 kg after a towing penalty of 10 kg.

When choosing an action, we considered the current position, time of day, remaining fishing time, previous observations of catches at different spots, accumulated catch, and distance to the harbor. Our experience demonstrated that avoiding penalties is not necessarily optimal, as maximizing the total net catch may require sacrificing an immediate reward or accepting a penalty.

=== Task 3
The fishing game can be formulated as a finite episodic Markov Decision Process (MDP), defined by the state space, action space, transition probabilities, reward function and discount factor.

*State space*

A state is represented by

$ s_t=(t,x_t,y_t) $

where $t in {0, dots, 11}$ is the current hour index and
$(x_t, y_t)$ represents the position of the boat. Since
the bay consists of $5 times 5$ cells and each day contains
12 decision hours, the number of nonterminal states is

$ |cal(S)| = 12 dot 5 dot 5 = 300 $


Including a separate absorbing terminal state gives 301 states.

*Action space*

At each time step, the agent can choose between five actions:

$ |cal(A)|=\{N,S,E,W,F\} $

corresponding to moving north, south, east, west, or fishing. Every action consumes one hour.

*Transitions and rewards*

State transitions are deterministic, as the next position is determined by the current position and chosen action. Moving outside the bay leaves the position unchanged. Fishing rewards are stochastic and depend on the fishing spot and time of day.

Let $C_t$ denote the catch during hour $t$. The reward is defined as

$ R_(t+1) = cases(
  C_t "," & t < 11,
  C_t - 5 d(p_(t+1), H) "," & t = 11,
) $

where $ d(p_{t+1},H) $ is the Manhattan distance between the resulting position and the harbor. Moving or fishing outside a fishing spot produces zero catch.

The objective is to maximize the expected total daily reward. Since all catches are equally valuable regardless of when they occur, the discount factor is $gamma=1 $.

*Markov property*

The current position and hour contain all the information necessary to determine the distribution of the next state and reward. The remaining time and distance to the harbor can be derived from these variables. Previous catches and actions do not influence future rewards under the original rules.

*Alternative rule*

If the boat loses its entire catch when failing to return to the harbor, the terminal penalty depends on the accumulated catch. Two boats with identical positions and times could therefore receive different terminal rewards. To preserve the Markov property with this reward formulation, the state must be extended to

$ s_t = (t, x_t, y_t, C_t^"total") $

where $ C_t^"total" $ represents the accumulated catch before the current action.

=== Task 4

The Bellman optimality equation expresses the optimal value
of a state as the maximum expected sum of the immediate
reward and the optimal future value:

$ v_*(s) = max_a sum_(s', r) p(s', r | s, a)
  [r + gamma v_*(s')]. $

Since the state transitions in the fishing game are
deterministic and $gamma = 1$, this simplifies to

$ V_t(p) = max_(a in cal(A))
  [macron(r)_t(p,a) + V_(t+1)(p')], $

where $macron(r)_t(p,a)$ is the expected immediate reward
and $p'$ is the resulting position.

At 17:00, only one action remains before the episode
terminates. Since no future rewards can be obtained after
18:00, the terminal value is zero. Therefore,

$ V_11(p) = max_(a in cal(A))
  [macron(C)_11(p,a) - 5 d(p',H)]. $

Unlike conventional value iteration, the fishing game has a finite horizon, and every action advances time by one hour. Consequently, the value of a state depends exclusively on states at the following hour. Starting from the final decision hour and proceeding backwards ensures that all required future values have already been computed optimally. A single backward pass is therefore sufficient to determine the optimal value function and policy. This method is known as backward induction.

=== Task 5
The optimal policy was computed using backward induction. For each state, all five possible actions were evaluated using the known environment model. The action maximizing the sum of the expected immediate reward and the optimal future value was stored in the policy table.

For Group 30, the optimal expected daily net catch is 45.4 kg. The optimal route consists of travelling to Spot 3 during the first three hours and fishing there from 09:00 to 13:00. The boat then moves east to Spot 2 and fishes from 14:00 until 18:00.

The expected gross catch is 55.4 kg. At nightfall, the boat remains two cells from the harbor, resulting in a towing penalty of 10 kg. Returning to the harbor would require sacrificing the final two fishing hours, which together provide an expected catch of 15.5 kg. Therefore, accepting the towing penalty is optimal.

The computed policy closely resembles the improved strategy developed in Task 2. However, the optimal policy remains at Spot 3 for one additional hour compared to the strategy used on day 44 and consistently accepts the towing penalty.

=== Task 6
To investigate the influence of the reward function on the optimal policy, the towing cost was varied between 0 and 20 kg per cell while keeping the remaining environment parameters unchanged.

For towing costs below 6.9 kg per cell, the optimal policy remains unchanged, and the boat continues fishing until nightfall. When the towing cost exceeds 6.9 kg per cell, the boat sacrifices its final fishing hour to move one cell towards the harbor. When the towing cost exceeds 8.6 kg per cell, the boat sacrifices both final fishing hours and returns completely to the harbor.

At towing costs above 8.6 kg per cell, the optimal expected net catch remains constant at 39.9 kg, since the boat no longer incurs a towing penalty. At the threshold values, the corresponding adjacent strategies are equally profitable.

These results demonstrate how modifying the reward function changes the optimal policy, even though the state space, action space and transition dynamics remain unchanged. The agent balances the expected reward from additional fishing against the cost of remaining away from the harbor.

= Part II: Planning with a known model 
= Part III: Learning without the model
== Task 7
Q-learning is a reinforcement learning algorithm that learns the expected future return of each state-action pair. In our fishing game, the agent maintains a Q-table containing an estimate of the expected return for each hour, boat position and possible action. This return takes into account future rewards, including fish caught and any towing cost.

After each hour at sea, the agent updates the estimated action-value $Q(S_t, A_t)$ for the state and action it has just experienced. This value estimates how beneficial it is to take action $A_t$ in state $S_t$ and then follow an optimal policy.

From Section 6.5, we have the Q-learning update equation:

$
  Q(S_t, A_t) arrow.l Q(S_t, A_t) + alpha [
    R_(t+1) + gamma max_(a) Q(S_(t+1), a)
    - Q(S_t, A_t)
  ]
$

Where:
- $Q(S_t, A_t)$: The estimated value of taking action $A_t$ in state $S_t$.
- $alpha$: The step-size parameter.
- $R_(t+1)$: The reward received after taking the action.
- $gamma$: The discount factor.
- $S_(t+1)$: The next state reached after taking the action.
- $max_a Q(S_(t+1), a)$: The highest estimated action-value among the possible actions in the next state.

The update uses the reward received, the current Q-value and the maximum estimated future value of the next state. If the day has ended, there is no future reward to consider, so the update uses only the immediate reward.

The agent chooses actions using an epsilon-greedy strategy. With probability $epsilon$, it selects a random action to explore the environment. Otherwise, it chooses the action with the highest estimated Q-value.

Exploration is important because the agent initially 
doesn't know which fishing spots are profitable. For exemple, the agent might prefer fishing close to the harbor because it's convenient. However, moving to a further away fishing spot might produce a much higher catch later. In other words, exploration allows the agent to improve its decisions rather than repeatedly choosing the actions that initially appear best.

== Task 8
For us, the best plan from Task 5 achieves an expected daily catch of 45.4 kg, while our Q-learning agent learned a route with an expected catch of 38.8 kg. This means that the learned route catches 6.6 kg less per day than the best plan.

#figure(
  image("images/comparison.png", width: 85%),
  caption: [Q-learning performance compared with the best plan.],
)

The agent improves rapidly at first, before stabilising at around 28–30 kg per day. Despite some fluctuations, further training leads to little improvement.

#figure(
  image("images/comparison_1.png", width: 85%),
  caption: [Comparison of the best and learned fishing routes.],
)

The routes also differ. The best plan starts at Spot 1, where it fishes from 09:00 to 13:00, before moving to Spot 2 and fishing there for the rest of the day. The learned route starts at Spot 0 and fishes there from 08:00 to 14:00. It then moves to Spot 2 and fishes from 16:00 to 18:00.

Our Q-learning agent never settles at the harbour, but tends to stay close to it. This behaviour relates to what we learned in Project 1 about exploration and initial values. With an exploration rate of ε = 0.1 and initial Q-values of zero, the agent may not explore distant spots enough to discover potentially better routes.

Both strategies accept two towing penalty at the end of the day instead of returning to the harbour. One interpretation is that continuing to fish is more profitable than spending the final hours returning. However, the learned route does not make the best use of the available fishing spots and time.


== Task 9
=== Number of training days
We compared three agents trained for 1000, 5000 and 10000 days. 

#figure(
  image("images/training_days.png", width: 85%),
  caption: [Learning curves for different training days.],
)

Observation and explanation:\
The learning curve improves quickly at first and then gradually stabilises around 30 kg per day. The graph shows that the agent learns most of its effective behaviour during the first 1000 days, with only minor improvements from additional training.

=== Exploration rate
We compared three epsilon values of 0.04, 0.1 and 0.3.

#figure(
  image("images/exploration_rate.png", width: 85%),
  caption: [Learning curves for different exploration rates.],
)

Observation and explanation:\
The agents with epsilon 0.04 and 0.1 achieve similar results, reaching around 30 kg per day. The agent with epsilon 0.4 performs considerably worse, suggesting that too much random exploration prevents the agent from taking good actions. 

=== Initial Q-values
We compared three initial values of -15.0, 5 and 25.
#figure(
  image("images/initialq_values.png", width: 85%),
  caption: [Learning curves for different initial Q-values.],
)

Observation and explanation:\
The initial value of 0 learns quickly and reaches around 30 kg per day. The value of 25 starts with more unstable performance but eventually achieves the highest catch. The value of -15 learns more steadily but reaches a lower final catch.

=== Towing cost
We compared three towing costs of 0.02, 0.5 kg and 10 kg per cell. 
#figure(
  image("images/towing_cost.png", width: 85%),
  caption: [Learning curves for different towing costs.],
)

Observation and explanation:\
The agent with gamma 0.5 performs best, reaching around 28 kg per day. Gamma 0.02 reaches approximately 26 kg, while gamma 10 performs much worse. This could imply that giving too much weight to future rewards can negatively affect learning in this experiment.

= Part IV: Safe or fast 
== Task 10
Both methods update $Q(S, A)$ after each hour, but they use a different target. Q-learning uses the best next action: $R + gamma max_a Q(S', a)$. It learns the best plan, as if the agent will stop exploring. SARSA uses the next action that the agent really chooses: $R + gamma Q(S', A')$. This action can be a random one, so SARSA learns the value of the exploring agent.

In our stormy bay, spot 0 gives 8.1 kg per hour, but it has rocks on three sides. Spot 1 gives 6.0 kg per hour, and it is in a corner with no rock around it. Both spots are 4 cells from the harbor. With ε = 0.1, a boat fishing at spot 0 makes a random move into a rock with probability 0.1 × 3/5 = 6% per hour. Q-learning does not see this risk, because it always assumes the best next action. So we predicted that Q-learning would learn spot 0. SARSA sees the wrecks (−50 kg), so spot 0 looks worse to it. So we predicted that SARSA would learn the safe spot 1. This is like the cliff walking example in the book (Example 6.6).

== Task 11
We use α = 0.1 and γ = 1, as in Task 8: the day is short, so every hour counts the same. We use 5 runs because one run can be lucky.

#figure(
  table(
    columns: (auto, 1fr, 1fr, 1fr, 1fr),
    align: center,
    inset: 5pt,
    stroke: 0.5pt + black,
    table.header(
      table.cell(fill: rgb("#9fb6c6"))[*Method*],
      table.cell(fill: rgb("#9fb6c6"))[*Learned spot*],
      table.cell(fill: rgb("#9fb6c6"))[*Learned route (kg)*],
      table.cell(fill: rgb("#9fb6c6"))[*Last 2,000 days (kg/day)*],
      table.cell(fill: rgb("#9fb6c6"))[*Wrecks per run*],
    ),
    [Q-learning], [0 (5 of 5 runs)], [44.8], [13.1], [5,993],
    [SARSA], [1 (5 of 5 runs)], [23.4], [14.8], [1,595],
  ),
  caption: [ε = 0.1, initial values 50 kg, 20,000 days, mean of 5 runs. Learned route: expected catch without exploration.],
) <sarsa-q>

Our prediction was right in all 5 runs. Q-learning learns the best route: 8 hours at spot 0, then it is towed back (44.8 kg). But while it explores, it wrecks on 30% of the days, so it brings back only 13.1 kg per day. SARSA learns the safe route to spot 1. It wrecks on only 8% of the days, so it brings back more fish while it explores (14.8 kg per day). But its route is much worse once it stops exploring (23.4 kg). It is not even the best route to spot 1 (28 kg), because its values describe the exploring agent.

== Task 12
#figure(
  table(
    columns: (auto, 1fr, 1fr, 1fr),
    align: center,
    inset: 5pt,
    stroke: 0.5pt + black,
    table.header(
      table.cell(fill: rgb("#9fb6c6"))[*Decay*],
      table.cell(fill: rgb("#9fb6c6"))[*Final ε*],
      table.cell(fill: rgb("#9fb6c6"))[*Q-learning*],
      table.cell(fill: rgb("#9fb6c6"))[*SARSA*],
    ),
    [100], [0.0005], [spot 0, 44.6 kg/day], [spot 0, 44.5 kg/day],
    [1,000], [0.005], [spot 0, 42.8 kg/day], [spot 0, 40.7 kg/day],
    [10,000], [0.033], [spot 0, 32.1 kg/day], [spot 1, 21.7 kg/day],
  ),
  caption: [ε = 0.1 / (1 + day / decay), same settings, mean of 5 runs, catch over the last 2,000 days.],
) <decay>

When ε decreases fast (decay 100 or 1,000), SARSA also learns spot 0, and both methods get close to the best plan. When ε goes to 0, the next action is the greedy one, so SARSA and Q-learning learn the same thing. When ε decreases slowly (decay 10,000), ε is still 0.033 at the end, so SARSA still learns the safe spot. The danger of spot 0 comes from the random moves, not from the plan. Q-learning is fast: it learns the best plan, whatever the exploration. SARSA is safe: it takes the exploration into account. Once the agent stops exploring, they agree.

= Contributions
When  working  on  this  project,  we  tried  our  best  to  divide  the  work  equally  among  each
other, which we feel like we succeeded in. Even though we worked on different tasks, everyone has
contributed the same amount to the project.

*Kaisa*: My contribution to this project\
*Synne*: My contribution to this project was task 7, 8 and 9 in part 3.\
*Fayad*: My contribution to this project was Part IV (tasks 10, 11 and 12).