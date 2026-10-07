import { AppHeader, AppShell } from "../../../components/app-shell";
import { GroupCreator } from "../../../components/group-creator";

export default function NewGroupPage() {
  return <AppShell><AppHeader title="Create a group" subtitle="Bring together the people you plan with most." /><div className="create-group-layout"><GroupCreator /><aside className="card group-preview"><span className="section-kicker">READY WHEN YOU ARE</span><div className="group-cover">◒</div><h2>Your next group</h2><p>Add friends when invite links are enabled.</p></aside></div></AppShell>;
}
