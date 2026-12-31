{ config, pkgs, ... }:

let
  username = config.username;
  group = config.users.users.${username}.group or "users";
  home = config.users.users.${username}.home;
  AuthorizedKey = config.openssh.settings.AuthorizedKey;
  X11Forwarding = config.openssh.settings.X11Forwarding or false;
in {
  system.activationScripts.ssh = ''
    # no rm for keeping credentials, adding -p
    mkdir -p ${home}/.ssh
    chown ${username}:${group} ${home}/.ssh
    chmod 700 ${home}/.ssh

    test -f ${home}/.ssh/config || cp ${./config.template} ${home}/.ssh/config
    chown ${username}:${group} ${home}/.ssh/config
    chmod 600 ${home}/.ssh/config

    test -f ${home}/.ssh/authorized_keys || echo "${AuthorizedKey}" > ${home}/.ssh/authorized_keys
    chown ${username}:${group} ${home}/.ssh/authorized_keys
    chmod 600 ${home}/.ssh/authorized_keys

    test -f ${home}/.ssh/allowed_signers || cp ${./allowed_signers.template} ${home}/.ssh/allowed_signers
    chown ${username}:${group} ${home}/.ssh/allowed_signers
    chmod 600 ${home}/.ssh/allowed_signers

    # xauth with complain unless ~/.Xauthority exists
    test -f ${home}/.Xauthority || touch ${home}/.Xauthority

  '';

  environment.systemPackages = with pkgs; [
    openssh
  ];
  
  services.openssh.enable = true;
  services.openssh.settings.PermitRootLogin = "no";                 # NEVER something else
  services.openssh.settings.PasswordAuthentication = false;
  services.openssh.settings.KbdInteractiveAuthentication = false;
  services.openssh.settings.X11Forwarding = X11Forwarding;
  services.openssh.settings.UsePAM = false;                         # Everything off that is not necessary
  services.openssh.settings.AllowUsers = [ "${username}" ];         # You can never be too strict
}
