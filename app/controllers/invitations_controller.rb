class InvitationsController < ApplicationController
  before_action :authenticate_user!, except: [:accept, :accept_invitation]
  before_action :require_admin!, except: [:accept, :accept_invitation]
  before_action :set_organization, except: [:accept, :accept_invitation]

  def new
    @invitation = @organization.invitations.build
  end

  def create
    @invitation = @organization.invitations.build(invitation_params)
    @invitation.invited_by = current_user
    
    if @invitation.save
      # Send invitation email
      InvitationMailer.invite_user(@invitation).deliver_now
      redirect_to @organization, notice: "Invitation sent to #{@invitation.email}! They will receive an email with a link to accept the invitation."
    else
      render :new, status: :unprocessable_entity
    end
  end
  
  def direct_add
    # Create user directly without invitation process
    temp_password = SecureRandom.alphanumeric(12) # Generate once
    
    # Check if user with this email already exists
    existing_user = User.find_by(email: params[:email])
    if existing_user
      if existing_user.organization == @organization
        redirect_to @organization, alert: "#{params[:email]} is already a member of this organization."
      else
        redirect_to @organization, alert: "A user with email #{params[:email]} already exists in another organization."
      end
      return
    end
    
    # Check user limit for free plans
    unless @organization.can_add_user?
      redirect_to @organization, alert: "User limit reached. Upgrade to Premium to add more team members."
      return
    end
    
    # Create user with explicit password setting
    user = User.new(
      first_name: params[:first_name],
      last_name: params[:last_name],
      email: params[:email],
      role: params[:role],
      organization: @organization
    )
    
    # Set password explicitly
    user.password = temp_password
    user.password_confirmation = temp_password
    
    # Email confirmation is already disabled in User model
    
    if user.save
      user.mark_as_temporary_password!
      
      # Verify the user can be found and has the correct password
      test_user = User.find_by(email: params[:email])
      if test_user&.valid_password?(temp_password)
        redirect_to @organization, notice: "#{user.full_name} has been added successfully! Email: #{user.email}, Password: #{temp_password} (User can log in immediately with these credentials)"
      else
        redirect_to @organization, alert: "User created but password verification failed. Please contact support."
      end
    else
      redirect_to @organization, alert: "Error adding user: #{user.errors.full_messages.join(', ')}"
    end
  end

  def accept
    @invitation = Invitation.find_by(token: params[:token])
    if @invitation.nil?
      redirect_to root_path, alert: "Invalid or expired invitation."
      return
    end
    
    if @invitation.accepted?
      redirect_to root_path, alert: "This invitation has already been accepted."
      return
    end
  end

  def accept_invitation
    @invitation = Invitation.find_by(token: params[:token])
    if @invitation.nil?
      redirect_to root_path, alert: "Invalid or expired invitation."
      return
    end
    
    if @invitation.accepted?
      redirect_to root_path, alert: "This invitation has already been accepted."
      return
    end

    # Check if user already exists
    existing_user = User.find_by(email: @invitation.email)
    if existing_user
      redirect_to root_path, alert: "A user with this email already exists."
      return
    end

    # Create user with provided password
    user = User.new(
      first_name: @invitation.first_name,
      last_name: @invitation.last_name,
      email: @invitation.email,
      role: @invitation.role,
      organization: @invitation.organization,
      password: params[:password],
      password_confirmation: params[:password_confirmation]
    )

    if user.save
      @invitation.accept!
      sign_in(user)
      redirect_to dashboard_path, notice: "Welcome to #{@invitation.organization.name}!"
    else
      @invitation = @invitation
      render :accept, status: :unprocessable_entity
    end
  end

  private

  def set_organization
    @organization = current_user.organization
  end

  def invitation_params
    params.require(:invitation).permit(:email, :first_name, :last_name, :role)
  end

  def require_admin!
    unless current_user.admin?
      redirect_to root_path, alert: "Access denied."
    end
  end
end
