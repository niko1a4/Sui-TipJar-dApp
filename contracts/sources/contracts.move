module contracts::contracts;
// === Imports ===
use sui::coin::{Self, Coin};
use sui::sui::SUI;
use sui::balance::{Self, Balance};
use sui::event;
// === Errors ===
const EInsufficientTip: u64 = 0;
const ENotOwner: u64 = 1;
const EInsufficientBalance: u64 = 2;
// === Structs ===
public struct CONTRACTS has drop{}

public struct TipJar has key{
    id: UID,
    owner: address,
    balance: Balance<SUI>,
    total_tips_received: u64,
    tip_count: u64,
}
// === Events ===
public struct TipReceived has copy, drop{
    tipper: address,
    amount: u64,
    total_balance: u64,
}
public struct TipsWithdrawn has copy, drop{
    owner: address,
    amount: u64,
    remaining_balance: u64,
}
// === Init Function===
fun init(_otw: CONTRACTS, ctx: &mut TxContext){
    let tip_jar= TipJar {
        id:object::new(ctx),
        owner: ctx.sender(),
        balance: balance::zero(),
        total_tips_received: 0,
        tip_count: 0,
    };
    transfer::share_object(tip_jar);
}
// === Public Functions ===
public entry fun send_tip_sponsored(tip_jar: &mut TipJar, mut payment: Coin<SUI>, amount: u64, ctx: &mut TxContext){
    assert!(amount > 0, EInsufficientTip);
    assert!(coin::value(&payment) >= amount, EInsufficientBalance);
    
    let tip_coin = coin::split(&mut payment, amount, ctx);
    
    let tip_balance = coin::into_balance(tip_coin);
    balance::join(&mut tip_jar.balance, tip_balance);
    
    tip_jar.total_tips_received = tip_jar.total_tips_received + amount;
    tip_jar.tip_count = tip_jar.tip_count + 1;
    
    event::emit(TipReceived {
        tipper: ctx.sender(),
        amount: amount,
        total_balance: balance::value(&tip_jar.balance),
    });
    
    if (coin::value(&payment) > 0) {
        transfer::public_transfer(payment, ctx.sender());
    } else {
        coin::destroy_zero(payment);
    }
}

public fun withdraw_tips(tip_jar: &mut TipJar, amount: u64, ctx: &mut TxContext){
    assert!(ctx.sender() ==tip_jar.owner, ENotOwner);
    assert!(balance::value(&tip_jar.balance)>= amount, EInsufficientBalance);

    let withdrawn_balance = balance::split(&mut tip_jar.balance, amount);
    let withdrawn_coin = coin::from_balance(withdrawn_balance, ctx);
    
    transfer::public_transfer(withdrawn_coin, tip_jar.owner);

    event::emit(TipsWithdrawn {
        owner: ctx.sender(),
        amount,
        remaining_balance: balance::value(&tip_jar.balance),
    });
}

public fun withdraw_all(tip_jar: &mut TipJar, ctx: &mut TxContext){
    assert!(ctx.sender()==tip_jar.owner, ENotOwner);

    let total_balance = balance::value(&tip_jar.balance);
    assert!(total_balance > 0, EInsufficientBalance);
    let withdrawn_balance = balance::withdraw_all(&mut tip_jar.balance);
    let withdrawn_coin= coin::from_balance(withdrawn_balance, ctx);

    transfer::public_transfer(withdrawn_coin, tip_jar.owner);

    event::emit(TipsWithdrawn {
        owner: tip_jar.owner,
        amount:total_balance,
        remaining_balance: 0,
    });
}
// === View Functions ===
 
public fun get_balance(tip_jar: &TipJar): u64 {
    balance::value(&tip_jar.balance)
}

public fun get_total_tips_received(tip_jar: &TipJar): u64 {
    tip_jar.total_tips_received
}

public fun get_tip_count(tip_jar: &TipJar): u64 {
    tip_jar.tip_count
}

public fun get_owner(tip_jar: &TipJar): address {
    tip_jar.owner
}
// === Test Functions ===
#[test_only]
public fun init_for_testing(ctx: &mut TxContext) {
    init(CONTRACTS {}, ctx);
}