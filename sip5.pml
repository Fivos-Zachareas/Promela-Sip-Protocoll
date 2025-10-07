mtype = { INVITE, TRYING100, RINGING180, OK200, ACK, BYE, RTP, REJECTED, BUSY,ack};


chan AlicetoDatalink     = [4] of { mtype };
chan ProxytoDatalink     = [4] of { mtype };
chan BobtoDatalink       = [4] of { mtype };
chan DatalinktoAlice     = [4] of { mtype };
chan DatalinktoProxy     = [4] of { mtype };
chan DatalinktoBob       = [4] of { mtype };

chan AliceToTcpSender = [4] of { mtype,bit};
chan AliceTcpSenderToDatalink = [4] of { mtype,bit };

chan DatalinkToTcpReceiverProxy = [4] of { mtype,bit };
chan TcpReceiverToProxy = [4] of { mtype,bit };

chan ProxyToTcpSender = [4] of { mtype,bit};
chan ProxyTcpSenderToDatalink = [4] of { mtype,bit };

chan DatalinkToTcpReceiverBob = [4] of { mtype,bit };
chan TcpReceiverToBob = [4] of { mtype,bit };

bool ok200_to_proxy = true;

init {

    run Alice();

    run Proxy();

    run Bob();

    run datalink();

    run tcp_sender_alice();

    run tcp_receiver_proxy();

    run tcp_sender_proxy();

    run tcp_receiver_bob();

}





proctype Alice() {

    mtype msg;
bit sq;
    AliceToTcpSender!INVITE,sq;

    DatalinktoAlice?msg;



    if

    :: msg == REJECTED ->

    :: msg == BUSY ->

    :: msg == TRYING100 ->

        DatalinktoAlice?msg;

    fi



    end_alice: do
	

    :: DatalinktoAlice?msg ->

        if

    	:: msg == REJECTED ->

    	:: msg == BUSY ->

        :: msg == RINGING180 ->

            DatalinktoAlice?msg;

        :: msg == OK200 ->

            AlicetoDatalink!ACK;

            DatalinktoAlice?RTP ->

            AlicetoDatalink!RTP;

            AlicetoDatalink!BYE;

            DatalinktoAlice?OK200 ->

            skip;

        fi

    od;

}



proctype Proxy() {
    mtype msg;
    	bit sq;
end_Proxy:TcpReceiverToProxy?msg,sq;

    if

    :: ProxytoDatalink!REJECTED;

    :: ProxytoDatalink!BUSY;

    :: ProxyToTcpSender!INVITE,sq ->

        ProxytoDatalink!TRYING100;

    fi



    end_lala: do

    :: DatalinktoProxy?REJECTED -> ProxytoDatalink!REJECTED;

    :: DatalinktoProxy?BUSY -> ProxytoDatalink!BUSY;

    :: DatalinktoProxy?RINGING180 ->
	if
	:: ProxytoDatalink!RINGING180;
	:: ProxytoDatalink!REJECTED;
	:: ProxytoDatalink!BUSY;
	fi
    :: DatalinktoProxy?OK200 ->
	if
	:: ProxytoDatalink!OK200;
	:: ProxytoDatalink!REJECTED;
    	:: ProxytoDatalink!BUSY;
	fi
    od;

}



proctype Bob() {

    mtype msg;
	bit sq;
    end_Bob: TcpReceiverToBob?msg,sq;
    
    if
	
    :: BobtoDatalink!BUSY;
    :: BobtoDatalink!REJECTED;
    :: BobtoDatalink!RINGING180 -> 
	if
	:: BobtoDatalink!BUSY;
    	:: BobtoDatalink!REJECTED;
	::BobtoDatalink!OK200;
	fi
    fi



    end_bob: do

    :: DatalinktoBob?ACK ->

        BobtoDatalink!RTP;
	
    :: DatalinktoBob?RTP;

    :: DatalinktoBob?BYE ->

        BobtoDatalink!OK200;

    od

}



proctype datalink() {
    mtype msg;
	bit seq_in;
         bit seq_num;
         
    end_datalink: do

	::AliceTcpSenderToDatalink?msg,seq_in->
	if
		::msg==ack->
             AliceToTcpSender!msg,seq_num;
             :: msg==INVITE->
            
	if
             ::DatalinkToTcpReceiverProxy!msg,seq_in;
		
            :: skip
	
            fi
           fi
            
             
             
             
          
	:: ProxyTcpSenderToDatalink?msg,seq_in ->
	if
		::msg==ack->
             ProxyToTcpSender!msg,seq_num;
             :: msg==INVITE->
            if

             ::DatalinkToTcpReceiverBob!msg,seq_in;

            :: skip

            fi
            
          fi
 

    :: AlicetoDatalink?msg ->


	if

        :: msg == ACK -> DatalinktoBob!msg;

        :: msg == RTP -> DatalinktoBob!msg;     

        :: msg == BYE -> DatalinktoBob!msg;

        fi


    
    :: ProxytoDatalink?msg ->

	if

        :: msg == TRYING100 ->DatalinktoAlice!msg;

        :: msg == RINGING180 ->DatalinktoAlice!msg;

        :: msg == OK200 ->DatalinktoAlice!msg;   

        :: msg == REJECTED ->DatalinktoAlice!msg;

        :: msg == BUSY ->DatalinktoAlice!msg;

        fi



    :: BobtoDatalink?msg ->

        if

        :: msg == REJECTED -> DatalinktoProxy!msg;

       :: msg == RINGING180 -> DatalinktoProxy!msg;

        :: msg == OK200 ->

            if

            :: ok200_to_proxy -> DatalinktoProxy!msg; ok200_to_proxy = false;

            :: else -> DatalinktoAlice!msg;

            fi

        :: msg == RTP -> DatalinktoAlice!msg;

        :: msg == BUSY -> DatalinktoProxy!msg;

        fi

    od;

}















proctype tcp_sender_alice() {
    mtype msg;
   bool seq_out, seq_in;
   bit sq;
	end_tert:AliceToTcpSender?msg,sq;
	
  end_tcpsender:do
  
        ::AliceTcpSenderToDatalink!msg,seq_out ->
           	 if
           	 :: AliceToTcpSender?ack,seq_in;
           	 
            		if
            		:: seq_in == seq_out -> 
            		seq_out = 1- seq_out; 
            
            		break;
            		:: else -> skip;
           	 	fi
           	 :: timeout -> skip;
	 fi
	
        od
}





proctype tcp_receiver_proxy() {
      bit seq_num;
   end_tcpreceiver: do
        ::DatalinkToTcpReceiverProxy?INVITE,seq_num->
        AliceTcpSenderToDatalink!ack,seq_num;
        TcpReceiverToProxy!INVITE,0;
od
}








proctype tcp_sender_proxy() {
mtype msg;
  bit seq_out, seq_in;
  bit sq;
	end_tert:ProxyToTcpSender?msg,sq;
end_tcpsender: do
 
        ::ProxyTcpSenderToDatalink!msg,seq_out ->
           	 if
           	 :: ProxyToTcpSender?ack, seq_in;
            		if
            		:: seq_in == seq_out -> 
            		seq_out = 1- seq_out; 
            		
            		break;
            		:: else -> skip
           	 	fi
           	 :: timeout -> skip;
	 fi
	
        od

}







proctype tcp_receiver_bob() {
      bit seq_num;
  end_tcpreceiver: do
        :: DatalinkToTcpReceiverBob?INVITE,seq_num->
         ProxyTcpSenderToDatalink!ack,seq_num;
         TcpReceiverToBob!INVITE,0;
        od
}