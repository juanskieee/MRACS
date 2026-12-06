<%@ Page Language="C#" AutoEventWireup="true" CodeBehind="Pages/Dashboard/index.aspx.cs" Inherits="MRACS.index" EnableSessionState="True" %>

<script runat="server">
    // Keep old bookmarks working without redirecting POST requests or WebMethods.
    protected override void OnPreInit(EventArgs e)
    {
        base.OnPreInit(e);
        if ((Request.HttpMethod == "GET" || Request.HttpMethod == "HEAD") && string.IsNullOrEmpty(Request.PathInfo))
        {
            Response.Redirect(ResolveUrl("~/Pages/Dashboard/index.aspx") + Request.Url.Query);
        }
    }
</script>
