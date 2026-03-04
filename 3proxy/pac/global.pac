function FindProxyForURL(url, host) {

    var UseProxy = [];

    UseProxy.push("rutracker.org");
    UseProxy.push("rutracker.wiki");
    UseProxy.push("lurkmore.to");
    UseProxy.push("flibusta.is");
    UseProxy.push("flibusta.net");
    UseProxy.push("new-team.org");
    UseProxy.push("nnmclub.to");
    UseProxy.push("pokerstars.com");
    UseProxy.push("scarabey.org");
    UseProxy.push("facebook.com");
    UseProxy.push("fbcdn.net");
    UseProxy.push("facebook.net");
    UseProxy.push("instagram.com");
    UseProxy.push("cdninstagram.com");
    UseProxy.push("meduza.io");

    UseProxy.push("rutor.is");
    UseProxy.push("rustorka.com");
    UseProxy.push("kinozal.tv");
    UseProxy.push("hashicorp.com");
    UseProxy.push("tableau.com");


    for (var i = UseProxy.length - 1; i >= 0; i--) {
        if (shExpMatch(host, UseProxy[i]) || shExpMatch(host, "*." + UseProxy[i])) {
            return "PROXY proxy.vchu.net:3131";
        }
    }

    return "DIRECT";
}
