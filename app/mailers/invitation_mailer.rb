class InvitationMailer < ApplicationMailer
  def invite_user(invitation)
    @invitation = invitation
    @organization = invitation.organization
    @accept_url = accept_invitation_url(@invitation.token)
    
    mail(
      to: @invitation.email,
      subject: "You're invited to join #{@organization.name}"
    )
  end
end 