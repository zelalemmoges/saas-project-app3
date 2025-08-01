class Users::PasswordsController < Devise::PasswordsController
  skip_before_action :authenticate_user!
  skip_before_action :set_current_organization
  
  def new
    super
  end
  
  def create
    # Check if user exists and has a temporary password
    user = User.find_by(email: params[:user][:email])
    
    if user
      # Generate reset token and send email
      token = user.send_reset_password_instructions
      
      if successfully_sent?(user)
        message = "Password reset instructions have been sent to your email."
        if user.temporary_password?
          message += " Since you were added directly by an admin, you can also use the temporary password that was provided to you."
        end
        redirect_to new_user_session_path, notice: message
      else
        redirect_to new_user_password_path, alert: "There was an error sending the reset instructions."
      end
    else
      redirect_to new_user_password_path, alert: "No user found with that email address."
    end
  end
  
  def edit
    super
  end
  
  def update
    super do |resource|
      if resource.errors.empty?
        # Clear temporary password flag when user successfully resets password
        resource.clear_temporary_password! if resource.temporary_password?
      end
    end
  end
  
  private
  
  def after_resetting_password_path_for(resource)
    # After password reset, redirect to dashboard
    dashboard_path
  end
  
  def after_sign_in_path_for(resource)
    if resource.admin?
      resource.organization ? organization_path(resource.organization) : new_organization_path
    else
      dashboard_path
    end
  end
end 