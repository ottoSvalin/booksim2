// $Id$

/*
 Copyright (c) 2007-2015, Trustees of The Leland Stanford Junior University
 All rights reserved.

 Redistribution and use in source and binary forms, with or without
 modification, are permitted provided that the following conditions are met:

 Redistributions of source code must retain the above copyright notice, this
 list of conditions and the following disclaimer.
 Redistributions in binary form must reproduce the above copyright notice, this
 list of conditions and the following disclaimer in the documentation and/or
 other materials provided with the distribution.

 THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS" AND
 ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED
 WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
 DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT OWNER OR CONTRIBUTORS BE LIABLE FOR
 ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES
 (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES;
 LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON
 ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
 (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
 SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.
*/

// ----------------------------------------------------------------------
//
//  My: My Arbiter
//
// ----------------------------------------------------------------------

#include "my_arb.hpp"
#include <cmath>
#include <iostream>
#include <limits>

#include "random_utils.hpp"

using namespace std;

// Use this arbiter with priority = hop_count, so pri is the number of hops
// the packet has already travelled.
//
// A packet's weight grows exponentially with that hop count.  A packet that
// is far from its destination therefore gets a larger share of each
// arbitration, which compensates for the larger number of arbitrations it
// has to pass.  Selection is probabilistic, so every request keeps a
// non-zero chance of winning and cannot be starved.  The base 3 matches the
// number of flows that merge at an output in the hotspot experiment.
static const double WEIGHT_BASE = 3.0;

static double GetWeight(int pri) {
  // Speculative requests have the lowest priority; they only compete when
  // there is no normal request.
  if (pri < 0)
    return 0.0;

  return pow(WEIGHT_BASE, (double)pri);
}

MyArbiter::MyArbiter(Module *parent, const string &name, int size)
    : Arbiter(parent, name, size), _pointer(0) {}

void MyArbiter::PrintState() const {
  cout << "Distance-based probabilistic priority pointer: " << endl;
  cout << "  _pointer = " << _pointer << endl;
}

void MyArbiter::UpdateState() {
  if (_selected > -1)
    _pointer = (_selected + 1) % _size;
}

void MyArbiter::AddRequest(int input, int id, int pri) {
  Arbiter::AddRequest(input, id, pri);
}

int MyArbiter::Arbitrate(int *id, int *pri) {
  double total = 0.0;

  for (int input = 0; input < _size; ++input) {
    if (_request[input].valid)
      total += GetWeight(_request[input].pri);
  }

  _best_input = -1;

  if (total > 0.0) {
    // Pick one of the normal requests with probability proportional to its
    // weight.
    double ticket = RandomFloat() * total;
    for (int input = 0; input < _size; ++input) {
      if (!_request[input].valid)
        continue;

      double w = GetWeight(_request[input].pri);
      if (w <= 0.0)
        continue;

      ticket -= w;
      if (ticket < 0.0) {
        _best_input = input;
        break;
      }
    }

    // Guard against floating-point round-off at a boundary: if no request
    // was picked above, take the last one with a non-zero weight.
    if (_best_input == -1) {
      for (int input = 0; input < _size; ++input) {
        if (_request[input].valid && (GetWeight(_request[input].pri) > 0.0))
          _best_input = input;
      }
    }
  } else {
    // Only speculative requests are present: choose among them in
    // round-robin order.
    for (int input = 0; input < _size; ++input) {
      if (!_request[input].valid)
        continue;

      if ((_best_input == -1) || (((input - _pointer + _size) % _size) <
                                  ((_best_input - _pointer + _size) % _size))) {
        _best_input = input;
      }
    }
  }

  _selected = _best_input;

  return Arbiter::Arbitrate(id, pri);
}

void MyArbiter::Clear() {
  _highest_pri = numeric_limits<int>::min();
  _best_input = -1;
  Arbiter::Clear();
}
