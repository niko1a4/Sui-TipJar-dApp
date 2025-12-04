#[test_only]
module contracts::contracts_tests {
    use sui::test_scenario::{Self as ts, Scenario};
    use sui::coin::{Self, Coin};
    use sui::sui::SUI;
    use sui::test_utils;
    use contracts::contracts::{Self, TipJar};

    const OWNER: address = @0xA;
    const TIPPER1: address = @0xB;
    const TIPPER2: address = @0xC;
    const NON_OWNER: address = @0xD;

    fun setup_test(): Scenario {
        let mut scenario = ts::begin(OWNER);
        {
            contracts::init_for_testing(ts::ctx(&mut scenario));
        };
        scenario
    }

    fun mint_sui(amount: u64, scenario: &mut Scenario): Coin<SUI> {
        coin::mint_for_testing<SUI>(amount, ts::ctx(scenario))
    }

    #[test]
    fun test_init_tip_jar() {
        let mut scenario = setup_test();
        
        ts::next_tx(&mut scenario, OWNER);
        {
            let tip_jar = ts::take_shared<TipJar>(&scenario);
            
            assert!(contracts::get_balance(&tip_jar) == 0, 0);
            assert!(contracts::get_total_tips_received(&tip_jar) == 0, 1);
            assert!(contracts::get_tip_count(&tip_jar) == 0, 2);
            assert!(contracts::get_owner(&tip_jar) == OWNER, 3);
            
            ts::return_shared(tip_jar);
        };
        
        ts::end(scenario);
    }

    #[test]
    fun test_send_single_tip_sponsored() {
        let mut scenario = setup_test();
        
        ts::next_tx(&mut scenario, TIPPER1);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            let payment = mint_sui(100, &mut scenario);
            
            contracts::send_tip_sponsored(&mut tip_jar, payment, 100, ts::ctx(&mut scenario));
            
            assert!(contracts::get_balance(&tip_jar) == 100, 0);
            assert!(contracts::get_total_tips_received(&tip_jar) == 100, 1);
            assert!(contracts::get_tip_count(&tip_jar) == 1, 2);
            
            ts::return_shared(tip_jar);
        };
        
        ts::end(scenario);
    }

    #[test]
    fun test_send_tip_with_change() {
        let mut scenario = setup_test();
        
        ts::next_tx(&mut scenario, TIPPER1);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            let payment = mint_sui(500, &mut scenario);
            
            contracts::send_tip_sponsored(&mut tip_jar, payment, 100, ts::ctx(&mut scenario));
            
            assert!(contracts::get_balance(&tip_jar) == 100, 0);
            assert!(contracts::get_total_tips_received(&tip_jar) == 100, 1);
            
            ts::return_shared(tip_jar);
        };
        
        // Check that change was returned
        ts::next_tx(&mut scenario, TIPPER1);
        {
            let change = ts::take_from_sender<Coin<SUI>>(&scenario);
            assert!(coin::value(&change) == 400, 2);
            test_utils::destroy(change);
        };
        
        ts::end(scenario);
    }

    #[test]
    fun test_send_multiple_tips_sponsored() {
        let mut scenario = setup_test();
        
        ts::next_tx(&mut scenario, TIPPER1);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            let payment = mint_sui(100, &mut scenario);
            contracts::send_tip_sponsored(&mut tip_jar, payment, 100, ts::ctx(&mut scenario));
            ts::return_shared(tip_jar);
        };
        
        ts::next_tx(&mut scenario, TIPPER2);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            let payment = mint_sui(200, &mut scenario);
            contracts::send_tip_sponsored(&mut tip_jar, payment, 200, ts::ctx(&mut scenario));
            ts::return_shared(tip_jar);
        };
        
        ts::next_tx(&mut scenario, TIPPER1);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            let payment = mint_sui(50, &mut scenario);
            contracts::send_tip_sponsored(&mut tip_jar, payment, 50, ts::ctx(&mut scenario));
            
            assert!(contracts::get_balance(&tip_jar) == 350, 0);
            assert!(contracts::get_total_tips_received(&tip_jar) == 350, 1);
            assert!(contracts::get_tip_count(&tip_jar) == 3, 2);
            
            ts::return_shared(tip_jar);
        };
        
        ts::end(scenario);
    }

    #[test]
    #[expected_failure(abort_code = 0)]
    fun test_send_zero_tip_fails() {
        let mut scenario = setup_test();
        
        ts::next_tx(&mut scenario, TIPPER1);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            let payment = mint_sui(100, &mut scenario);
            contracts::send_tip_sponsored(&mut tip_jar, payment, 0, ts::ctx(&mut scenario));
            ts::return_shared(tip_jar);
        };
        
        ts::end(scenario);
    }

    #[test]
    #[expected_failure(abort_code = 2)]
    fun test_send_tip_insufficient_payment_fails() {
        let mut scenario = setup_test();
        
        ts::next_tx(&mut scenario, TIPPER1);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            let payment = mint_sui(50, &mut scenario);
            contracts::send_tip_sponsored(&mut tip_jar, payment, 100, ts::ctx(&mut scenario));
            ts::return_shared(tip_jar);
        };
        
        ts::end(scenario);
    }

    #[test]
    fun test_owner_withdraw_partial() {
        let mut scenario = setup_test();
        
        ts::next_tx(&mut scenario, TIPPER1);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            let payment = mint_sui(1000, &mut scenario);
            contracts::send_tip_sponsored(&mut tip_jar, payment, 1000, ts::ctx(&mut scenario));
            ts::return_shared(tip_jar);
        };
        
        ts::next_tx(&mut scenario, OWNER);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            contracts::withdraw_tips(&mut tip_jar, 400, ts::ctx(&mut scenario));
            
            assert!(contracts::get_balance(&tip_jar) == 600, 0);
            assert!(contracts::get_total_tips_received(&tip_jar) == 1000, 1);
            
            ts::return_shared(tip_jar);
        };
        
        ts::next_tx(&mut scenario, OWNER);
        {
            let withdrawn_coin = ts::take_from_sender<Coin<SUI>>(&scenario);
            assert!(coin::value(&withdrawn_coin) == 400, 2);
            test_utils::destroy(withdrawn_coin);
        };
        
        ts::end(scenario);
    }

    #[test]
    fun test_owner_withdraw_all() {
        let mut scenario = setup_test();
        
        ts::next_tx(&mut scenario, TIPPER1);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            let payment = mint_sui(500, &mut scenario);
            contracts::send_tip_sponsored(&mut tip_jar, payment, 500, ts::ctx(&mut scenario));
            ts::return_shared(tip_jar);
        };
        
        ts::next_tx(&mut scenario, OWNER);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            contracts::withdraw_all(&mut tip_jar, ts::ctx(&mut scenario));
            
            assert!(contracts::get_balance(&tip_jar) == 0, 0);
            assert!(contracts::get_total_tips_received(&tip_jar) == 500, 1);
            
            ts::return_shared(tip_jar);
        };
        
        ts::next_tx(&mut scenario, OWNER);
        {
            let withdrawn_coin = ts::take_from_sender<Coin<SUI>>(&scenario);
            assert!(coin::value(&withdrawn_coin) == 500, 2);
            test_utils::destroy(withdrawn_coin);
        };
        
        ts::end(scenario);
    }

    #[test]
    #[expected_failure(abort_code = 1)]
    fun test_non_owner_cannot_withdraw() {
        let mut scenario = setup_test();
        
        ts::next_tx(&mut scenario, TIPPER1);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            let payment = mint_sui(1000, &mut scenario);
            contracts::send_tip_sponsored(&mut tip_jar, payment, 1000, ts::ctx(&mut scenario));
            ts::return_shared(tip_jar);
        };
        
        ts::next_tx(&mut scenario, NON_OWNER);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            contracts::withdraw_tips(&mut tip_jar, 100, ts::ctx(&mut scenario));
            ts::return_shared(tip_jar);
        };
        
        ts::end(scenario);
    }

    #[test]
    #[expected_failure(abort_code = 1)]
    fun test_non_owner_cannot_withdraw_all() {
        let mut scenario = setup_test();
        
        ts::next_tx(&mut scenario, TIPPER1);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            let payment = mint_sui(1000, &mut scenario);
            contracts::send_tip_sponsored(&mut tip_jar, payment, 1000, ts::ctx(&mut scenario));
            ts::return_shared(tip_jar);
        };
        
        ts::next_tx(&mut scenario, NON_OWNER);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            contracts::withdraw_all(&mut tip_jar, ts::ctx(&mut scenario));
            ts::return_shared(tip_jar);
        };
        
        ts::end(scenario);
    }

    #[test]
    #[expected_failure(abort_code = 2)]
    fun test_withdraw_more_than_balance_fails() {
        let mut scenario = setup_test();
        
        ts::next_tx(&mut scenario, TIPPER1);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            let payment = mint_sui(100, &mut scenario);
            contracts::send_tip_sponsored(&mut tip_jar, payment, 100, ts::ctx(&mut scenario));
            ts::return_shared(tip_jar);
        };
        
        ts::next_tx(&mut scenario, OWNER);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            contracts::withdraw_tips(&mut tip_jar, 200, ts::ctx(&mut scenario));
            ts::return_shared(tip_jar);
        };
        
        ts::end(scenario);
    }

    #[test]
    #[expected_failure(abort_code = 2)]
    fun test_withdraw_all_with_zero_balance_fails() {
        let mut scenario = setup_test();
        
        ts::next_tx(&mut scenario, OWNER);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            contracts::withdraw_all(&mut tip_jar, ts::ctx(&mut scenario));
            ts::return_shared(tip_jar);
        };
        
        ts::end(scenario);
    }

    #[test]
    fun test_multiple_withdraw_cycles() {
        let mut scenario = setup_test();
        
        ts::next_tx(&mut scenario, TIPPER1);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            let payment = mint_sui(1000, &mut scenario);
            contracts::send_tip_sponsored(&mut tip_jar, payment, 1000, ts::ctx(&mut scenario));
            ts::return_shared(tip_jar);
        };
        
        ts::next_tx(&mut scenario, OWNER);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            contracts::withdraw_tips(&mut tip_jar, 300, ts::ctx(&mut scenario));
            assert!(contracts::get_balance(&tip_jar) == 700, 0);
            ts::return_shared(tip_jar);
        };
        
        ts::next_tx(&mut scenario, OWNER);
        {
            let coin = ts::take_from_sender<Coin<SUI>>(&scenario);
            test_utils::destroy(coin);
        };
        
        ts::next_tx(&mut scenario, TIPPER2);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            let payment = mint_sui(500, &mut scenario);
            contracts::send_tip_sponsored(&mut tip_jar, payment, 500, ts::ctx(&mut scenario));
            assert!(contracts::get_balance(&tip_jar) == 1200, 1);
            ts::return_shared(tip_jar);
        };
        
        ts::next_tx(&mut scenario, OWNER);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            contracts::withdraw_all(&mut tip_jar, ts::ctx(&mut scenario));
            assert!(contracts::get_balance(&tip_jar) == 0, 2);
            assert!(contracts::get_total_tips_received(&tip_jar) == 1500, 3);
            assert!(contracts::get_tip_count(&tip_jar) == 2, 4);
            ts::return_shared(tip_jar);
        };
        
        ts::next_tx(&mut scenario, OWNER);
        {
            let coin = ts::take_from_sender<Coin<SUI>>(&scenario);
            test_utils::destroy(coin);
        };
        
        ts::end(scenario);
    }

    #[test]
    fun test_tip_count_tracking() {
        let mut scenario = setup_test();
        
        let tip_amounts = vector[100u64, 50u64, 200u64, 75u64, 125u64];
        let mut i = 0;
        while (i < 5) {
            ts::next_tx(&mut scenario, TIPPER1);
            {
                let mut tip_jar = ts::take_shared<TipJar>(&scenario);
                let amount = *vector::borrow(&tip_amounts, i);
                let payment = mint_sui(amount, &mut scenario);
                contracts::send_tip_sponsored(&mut tip_jar, payment, amount, ts::ctx(&mut scenario));
                ts::return_shared(tip_jar);
            };
            i = i + 1;
        };
        
        ts::next_tx(&mut scenario, OWNER);
        {
            let tip_jar = ts::take_shared<TipJar>(&scenario);
            assert!(contracts::get_tip_count(&tip_jar) == 5, 0);
            assert!(contracts::get_total_tips_received(&tip_jar) == 550, 1);
            assert!(contracts::get_balance(&tip_jar) == 550, 2);
            ts::return_shared(tip_jar);
        };
        
        ts::end(scenario);
    }

    #[test]
    fun test_large_tip_amount() {
        let mut scenario = setup_test();
        
        ts::next_tx(&mut scenario, TIPPER1);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            let payment = mint_sui(1_000_000_000, &mut scenario);
            
            contracts::send_tip_sponsored(&mut tip_jar, payment, 1_000_000_000, ts::ctx(&mut scenario));
            
            assert!(contracts::get_balance(&tip_jar) == 1_000_000_000, 0);
            assert!(contracts::get_total_tips_received(&tip_jar) == 1_000_000_000, 1);
            
            ts::return_shared(tip_jar);
        };
        
        ts::end(scenario);
    }

    #[test]
    fun test_withdraw_exact_balance() {
        let mut scenario = setup_test();
        
        ts::next_tx(&mut scenario, TIPPER1);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            let payment = mint_sui(777, &mut scenario);
            contracts::send_tip_sponsored(&mut tip_jar, payment, 777, ts::ctx(&mut scenario));
            ts::return_shared(tip_jar);
        };
        
        ts::next_tx(&mut scenario, OWNER);
        {
            let mut tip_jar = ts::take_shared<TipJar>(&scenario);
            contracts::withdraw_tips(&mut tip_jar, 777, ts::ctx(&mut scenario));
            assert!(contracts::get_balance(&tip_jar) == 0, 0);
            ts::return_shared(tip_jar);
        };
        
        ts::next_tx(&mut scenario, OWNER);
        {
            let coin = ts::take_from_sender<Coin<SUI>>(&scenario);
            assert!(coin::value(&coin) == 777, 1);
            test_utils::destroy(coin);
        };
        
        ts::end(scenario);
    }
}