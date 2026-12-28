{ inputs, ... }:
{
  den.aspects.apps.hister = {
    homeManager = {
      imports = [ inputs.hister.homeModules.default ];
      services.hister.enable = true;
    };
  };
}
