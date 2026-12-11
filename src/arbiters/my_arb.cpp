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
#include <iostream>
#include <limits>

#include <cstdio>
#include <cassert>
#include "random_utils.hpp"

using namespace std ;


MyArbiter::MyArbiter( Module *parent, const string &name,
				      int size ) 
  : Arbiter( parent, name, size ), _pointer( 0 ) {
}

void MyArbiter::PrintState() const  {
  cout << "[MyArbiter] Round Robin Priority Pointer: " << endl ;
  cout << "  _pointer = " << _pointer << endl ;
}

void MyArbiter::UpdateState() {
  // update priority matrix using last grant
//  if (my_state == RR) {
//
//    if ( _selected > -1 ) 
//      _pointer = ( _selected + 1 ) % _size ;
//
//  }
//
}


void MyArbiter::AddRequest( int input, int id, int pri )
{

  //_num_req

  _best_input = input;

  Arbiter::AddRequest(input, id, pri);
}

int MyArbiter::Arbitrate( int* id, int* pri ) {
  
  // pri == hopcount
  
  printf("[MY ARB] ENTERED\n");

  _selected = -1;


  int tot_hops = 0;

  for(int i = 0; i < _size; i++){
    if(!_request[i].valid)
      continue;

    tot_hops += _request[i].pri;
  }

  printf("[MY ARB] L1\n");

  int winning_ticket = RandomInt(tot_hops-1);
  
  int base = 0;

  printf("[MY ARB] L2\n");

  for(int i = 0; i < _size; i++){
    if(!_request[i].valid)
      continue;
    
    printf("[MY ARB] L3-%i\n",i);

    if(base + _request[i].pri < winning_ticket){
      _selected = i;
      break;
    }
    base += _request[i].pri;
  }


  assert(_selected != -1);

  printf("[MY ARB] EXIT\n");

  return Arbiter::Arbitrate(id, pri);

  /*
   *
   *  // avoid running arbiter if it has not recevied at least two requests
  // (in this case, requests and grants are identical)
  if ( _num_reqs < 2 ) {
    
    _selected = _last_req ;
    
  } else {
    
    _selected = -1 ;

    for ( int input = 0 ; input < _size ; input++ ) {
      if(_request[input].valid) {
	
	bool grant = true;
	for ( int i = 0 ; i < _size ; i++ ) {
	  if ( _request[i].valid &&
	       ( ( ( _request[i].pri == _request[input].pri ) &&
		   _matrix[i][input]) ||
		 ( _request[i].pri > _request[input].pri )
		 ) ) {
	    grant = false ;
	    break ;
	  }
	}
	
	if ( grant ) {
	  _selected = input ;
	  break ; 
	}
      }
      
    }
  }
    
  return Arbiter::Arbitrate(id, pri);
   *
   *
   *
   *
   *
   *
   * */
}

void MyArbiter::Clear()
{
  _highest_pri = numeric_limits<int>::min();
  _best_input = -1;
  Arbiter::Clear();
}
