// Engine_PT2399

// Inherit methods from CroneEngine
Engine_PT2399 : CroneEngine {

	// PT2399 specific v0.1.0
	var server;
	var params;
	var buses;
	var syns;
	var oscs;
	var synOut;
	// PT2399 ^
    

	*new { arg context, doneCallback;
		^super.new(context, doneCallback);
	}

	alloc {
		// PT2399 specific v0.0.1
		var server = context.server;

    SynthDef("pt2399",{
      arg in;
      var snd = SoundIn.ar([0,1]);
      var fx = PT2399.ar(
          snd,
          inputLevel: Lag.kr(\input_db.kr(0),0.1),
          dryLevel: Lag.kr(\dry_db.kr(0),0.1),
          wetLevel: Lag.kr(\wet_db.kr(0),0.1),
          delayTime: Lag.kr(\delay_time.kr(50),0.007),
          feedbackHpf: \feedback_hpf.kr(20),
          feedback: Lag.kr(\feedback.kr(0),0.007),
          c3: \c3.kr(100),
          c6: \c6.kr(100),
          brightness: \brightness.kr(0),
          boostActivated: 0,
          passthrough: 0,
          oversample: 4
      );

      Out.ar(0,fx);
    }).add;

		server.sync;
    syns = Dictionary.new();
    syns.put(0,Synth.head(server,"pt2399",[
        \in: 0,
    ]));
		server.sync;


		"done loading.".postln;
		this.addCommand("set","isf",{ arg msg;
			var id=msg[1];
			var k=msg[2];
			var v=msg[3];
      syns.at(id).set(k,v);
		});

	}


	free {
		syns.keysValuesDo({ arg k, val;
			["freeing",val].postln;
			val.free;
		});
		["freeing",synOut].postln;
	}
}