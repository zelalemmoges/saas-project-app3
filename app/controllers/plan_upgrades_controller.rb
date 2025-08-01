class PlanUpgradesController < ApplicationController
  before_action :require_admin!
  before_action :set_organization
  
  def new
    @organization = current_user.organization
  end
  
  def create
    # Simulate credit card processing
    credit_card_params = params[:credit_card]
    
    # Validate credit card details (fake validation)
    if credit_card_params[:number].blank? || credit_card_params[:expiry].blank? || credit_card_params[:cvv].blank?
      redirect_to new_plan_upgrade_path, alert: "Please fill in all credit card details."
      return
    end
    
    # Simulate processing delay
    sleep(1)
    
    # Simulate successful payment (in real app, this would call a payment processor)
    if process_payment(credit_card_params)
      @organization.upgrade_to_premium!
      redirect_to @organization, notice: "🎉 Successfully upgraded to Premium plan! Your organization now has unlimited projects and premium features."
    else
      redirect_to new_plan_upgrade_path, alert: "Payment failed. Please check your credit card details and try again."
    end
  end
  
  private
  
  def set_organization
    @organization = current_user.organization
  end
  
  def process_payment(credit_card_params)
    # Fake payment processing - always succeeds for demo purposes
    # In a real app, this would integrate with Stripe, PayPal, etc.
    
    # Simulate some validation
    card_number = credit_card_params[:number].gsub(/\s/, '')
    
    # Accept any card number that looks valid (16 digits)
    return false unless card_number.length == 16 && card_number.match?(/^\d+$/)
    
    # Accept any expiry date in MM/YY format
    return false unless credit_card_params[:expiry].match?(/^\d{2}\/\d{2}$/)
    
    # Accept any 3-4 digit CVV
    return false unless credit_card_params[:cvv].match?(/^\d{3,4}$/)
    
    # Simulate 95% success rate
    rand > 0.05
  end
end 