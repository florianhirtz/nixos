{ ... }:

{
  programs.thunderbird = {
    enable = true;
    profiles.default.isDefault = true;
  };

  accounts.email.accounts = {
    personal = {
      primary = true;
      address = "florianbasil.hirtz@gmail.com";
      realName = "Florian Hirtz";
      userName = "florianbasil.hirtz@gmail.com";
      flavor = "gmail.com";
      thunderbird.enable = true;
    };
    uzh = {
      address = "florianbasil.hirtz@uzh.ch";
      userName = "florianbasil.hirtz@uzh.ch";
      realName = "Florian Hirtz";
      flavor = "outlook.office365.com";
      thunderbird.enable = true;
    };
    suterweg = {
      address = "florian@suterweg.ch";
      realName = "Florian Hirtz";
      userName = "florian@suterweg.ch";
      flavor = "gmail.com";
      thunderbird.enable = true;
    };
  };
}
