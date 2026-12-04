// Synaptix BenchBox public beta 0.2.1 — dimensions in mm
/* [Output] */
part = "base"; // [base,lid]
/* [Enclosure] */
inner_x=60;
inner_y=35;
inner_z=18;
wall=2.4;
floor=2.4;
lid=2.4;
/* [Lid fasteners] */
post_d=7;
pilot_d=2.5;
post_h=5;
screw_clearance=3.3;
/* [PCB mounts] */
// Edit the list of XY coordinates in the source or via -D; measured from the inner cavity corner.
pcb_holes=[[12,9],[48,9],[12,26],[48,26]];
pcb_post_d=5;
pcb_pilot=2;
pcb_post_h=4;
/* [Connector] */
usb_width=12;
usb_height=8;
usb_x=30;
usb_z=5;
/* [Ventilation] */
vented=true;
vent_count=5;
vent_pitch=6;
vent_width=2.4;
vent_length=14;
/* [Advanced] */
min_gap=0.8;
/* [Hidden] */
$fn=48;
X=inner_x+2*wall; Y=inner_y+2*wall; H=inner_z+floor;
corner=post_d/2+0.5;
fasteners=[[wall+corner,wall+corner],[X-wall-corner,wall+corner],[wall+corner,Y-wall-corner],[X-wall-corner,Y-wall-corner]];
assert(inner_x>2*corner+post_d && inner_y>2*corner+post_d,"Box too small for corner bosses");
assert(min_gap>0 && wall>=min_gap && floor>=min_gap && lid>=min_gap);
assert(pilot_d>0 && pcb_pilot>0 && post_d>=pilot_d+2*min_gap && pcb_post_d>=pcb_pilot+2*min_gap);
assert(screw_clearance>=pilot_d && screw_clearance<=post_d-2*min_gap);
assert(usb_width>0 && usb_height>0 && usb_x-usb_width/2>=min_gap && usb_x+usb_width/2<=inner_x-min_gap && usb_z>=0 && usb_z+usb_height<=inner_z-min_gap,"Connector outside safe wall area");
assert(post_h>0 && pcb_post_h>0 && post_h<=inner_z && pcb_post_h<=inner_z);
// Reject connector cuts intersecting mounting posts (including cutter overrun).
function connector_distance(px,py)=norm([max(abs(px-usb_x)-usb_width/2,0),max(py-0.1,0)]);
for(q=fasteners) {
 assert(connector_distance(q[0]-wall,q[1]-wall)>=post_d/2,"Connector intersects lid boss");
}
for(p=pcb_holes) {
 if(usb_z<pcb_post_h) {
  assert(connector_distance(p[0],p[1])>=pcb_post_d/2,"Connector intersects PCB post");
 }
}
for(p=pcb_holes){
 assert(p[0]>=pcb_post_d/2+min_gap && p[0]<=inner_x-pcb_post_d/2-min_gap && p[1]>=pcb_post_d/2+min_gap && p[1]<=inner_y-pcb_post_d/2-min_gap,"PCB post outside cavity");
 for(q=fasteners) assert(norm([wall+p[0]-q[0],wall+p[1]-q[1]])>=(pcb_post_d+post_d)/2+min_gap,"PCB post conflicts with lid boss");
}
if(len(pcb_holes)>1) for(i=[0:len(pcb_holes)-2]) for(j=[i+1:len(pcb_holes)-1]) assert(norm(pcb_holes[i]-pcb_holes[j])>=pcb_post_d+min_gap,"PCB posts overlap");
if(vented){
 assert(vent_count>=1 && vent_count%1==0 && vent_width>0 && vent_length>0 && vent_pitch>=vent_width+min_gap);
 assert((vent_count-1)*vent_pitch+vent_width<=inner_x-2*min_gap && vent_length<=inner_y-2*min_gap,"Vent pattern too large");
 for(i=[0:vent_count-1]) for(q=fasteners){
  vx=X/2+(i-(vent_count-1)/2)*vent_pitch;
  assert(norm([max(abs(vx-q[0])-vent_width/2,0),max(abs(Y/2-q[1])-vent_length/2,0)])>=screw_clearance/2+min_gap,"Vent conflicts with screw hole");
 }
}
module base(){
 difference(){
  union(){
   difference(){cube([X,Y,H]);translate([wall,wall,floor])cube([inner_x,inner_y,inner_z+0.1]);}
   for(p=fasteners) translate([p[0],p[1],floor-0.1]) cylinder(d=post_d,h=inner_z+0.1);
   for(p=pcb_holes) translate([wall+p[0],wall+p[1],floor-0.1]) cylinder(d=pcb_post_d,h=pcb_post_h+0.1);
  }
  for(p=fasteners) translate([p[0],p[1],H-post_h]) cylinder(d=pilot_d,h=post_h+0.1);
  for(p=pcb_holes) translate([wall+p[0],wall+p[1],floor]) cylinder(d=pcb_pilot,h=pcb_post_h+0.1);
  translate([wall+usb_x-usb_width/2,-0.1,floor+usb_z])cube([usb_width,wall+0.2,usb_height]);
 }
}
module cover(){difference(){cube([X,Y,lid]);for(p=fasteners)translate([p[0],p[1],-0.1])cylinder(d=screw_clearance,h=lid+0.2);if(vented)for(i=[0:vent_count-1])translate([X/2+(i-(vent_count-1)/2)*vent_pitch-vent_width/2,Y/2-vent_length/2,-0.1])cube([vent_width,vent_length,lid+0.2]);}}
if(part=="base")base();else if(part=="lid")cover();else assert(false,"Unknown part");
