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
= Part IV: Safe or fast 
= Contributions
