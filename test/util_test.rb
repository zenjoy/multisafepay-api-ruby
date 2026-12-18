require 'helper'

class UtilTest < Test::Unit::TestCase
  def test_underscore
    assert_equal 'order_id', MultiSafePay::Util.underscore('orderId')
    assert_equal 'order_id', MultiSafePay::Util.underscore('OrderId')
    assert_equal 'html_parser', MultiSafePay::Util.underscore('HTMLParser')
    assert_equal 'ab_cd_ef', MultiSafePay::Util.underscore('ABCdEf')
    assert_equal 'multi_safe_pay/order', MultiSafePay::Util.underscore('MultiSafePay::Order')
    assert_equal 'payment_options', MultiSafePay::Util.underscore('payment-options')
    assert_equal 'id', MultiSafePay::Util.underscore(:id)
  end

  def test_nested_underscore_keys
    input = { 'paymentDetails' => { 'cardExpiryDate' => '1225' }, 'relatedTransactions' => [{ 'transactionId' => 1 }] }
    expected = { 'payment_details' => { 'card_expiry_date' => '1225' }, 'related_transactions' => [{ 'transaction_id' => 1 }] }

    assert_equal expected, MultiSafePay::Util.nested_underscore_keys(input)
  end

  # The previous /([A-Z]+)([A-Z][a-z])/ took quadratic time on long runs of
  # capitals (seconds for 50k characters on Ruby < 3.2).
  def test_underscore_runs_in_linear_time_on_long_capital_runs
    input = 'A' * 50_000

    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    result = MultiSafePay::Util.underscore(input)
    elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - started

    assert_equal 'a' * 50_000, result
    assert_operator elapsed, :<, 0.5
  end
end
