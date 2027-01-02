-- Keep the animations off the login path. Load once on the first visit.
local clips
local function loadOriginals()
-- BEGIN CLIPS
clips={
    {name="FlipWhisk",place="Butterbell Inn",line="Perfect landing. Wrong plate.",reply="The hat counts as a plate.",seconds=6,poster=48,tracks={
        {51,{0,118,406,170},{25,118,406,170},{50,118,406,170},{75,118,406,170},{100,118,406,170}},
        {0,{0,113,310,191},{25,107,300,191},{50,113,310,191},{75,119,320,191},{100,113,310,191}},
        {37,{0,264,346,76},{20,264,334,76},{43,251,116,76},{76,251,116,76},{100,264,346,76}},
        {21,{15,267,378,68,0},{29,257,304,91},{43,247,177,113},{76,247,177,113},{92,264,376,87,0}},
        {29,{22,243,347,4,0},{29,295,311.43,42},{40,304.36,331.43,29.4,0}},
        {29,{22,243,347,4,0},{29,299.8,374.24,42},{40,310.03,394.24,29.4,0}},
        {29,{22,243,347,4,0},{29,247.81,409.82,42},{40,248.67,429.82,29.4,0}},
        {29,{22,243,347,4,0},{29,191,382.57,42},{40,181.64,402.57,29.4,0}},
        {29,{22,243,347,4,0},{29,186.2,319.76,42},{40,175.97,339.76,29.4,0}},
        {29,{22,243,347,4,0},{29,238.19,284.18,42},{40,237.33,304.18,29.4,0}},
        {26,{48,114,184,6,0},{53,114,178,77.28},{58,114,176,69},{83,114,166,55.2,0}},
        {17,{65,164,159,6,0},{70,164,153,51.52},{75,164,151,46},{96,164,141,36.8,0}}
    }},
    {name="TorqueTink",place="Copper Reef",line="Zero to sixty in one sneeze.",reply="Do the brakes cost extra?",seconds=6,poster=50,tracks={
        {51,{0,182,400,209},{25,182,400,209},{50,182,400,209},{75,182,400,209},{100,182,400,209}},
        {35,{0,184,268,266},{25,184,259,266},{50,184,268,266},{75,184,277,266},{100,184,268,266}},
        {6,{0,176,287,190},{21,179,277,195},{28,185,267,16,0},{78,186,267,16,0},{86,188,268,201},{100,176,287,190}},
        {1,{25,181,276,30,0},{33,181,223,208},{42,181,314,188},{56,181,292,188},{75,181,314,188},{82,186,267,16,0}},
        {18,{23,182,258,4,0},{30,281.04,190.24,32},{41,298.87,210.24,22.4,0}},
        {18,{23,182,258,4,0},{30,277.05,331.25,32},{41,294.15,351.25,22.4,0}},
        {18,{23,182,258,4,0},{30,141.7,371.03,32},{41,134.45,391.03,22.4,0}},
        {18,{23,182,258,4,0},{30,62.05,254.6,32},{41,40.46,274.6,22.4,0}},
        {18,{23,182,258,4,0},{30,148.16,142.87,32},{41,142.07,162.87,22.4,0}},
        {25,{78,187,265,4,0},{85,256.33,217.57,32},{96,268.81,237.57,22.4,0}},
        {25,{78,187,265,4,0},{85,253.53,316.28,32},{96,265.51,336.28,22.4,0}},
        {25,{78,187,265,4,0},{85,158.79,344.12,32},{96,153.71,364.12,22.4,0}},
        {25,{78,187,265,4,0},{85,103.03,262.62,32},{96,87.92,282.62,22.4,0}},
        {25,{78,187,265,4,0},{85,163.32,184.41,32},{96,159.05,204.41,22.4,0}},
        {26,{44,257,157,6,0},{49,257,151,58.24},{54,257,149,52},{72,257,139,41.6,0}}
    }},
    {name="VialViolet",place="Moonwell Market",line="You asked if it really works.",reply="We can still see your glasses.",seconds=6,poster=55,tracks={
        {51,{0,176,389,206},{25,176,389,206},{50,176,389,206},{75,176,389,206},{100,176,389,206}},
        {9,{0,173,295,212},{25,173,281,212},{50,173,295,212},{75,173,309,212},{100,173,295,212}},
        {19,{3,166,289,8,0},{17,56,98,51},{35,46,385,40},{46,45,424,25,0}},
        {19,{11,166,289,8,0},{25,97,129,51},{43,90,385,40},{54,89,424,25,0}},
        {19,{19,166,289,8,0},{33,138,160,51},{51,134,385,40},{62,133,424,25,0}},
        {19,{27,166,289,8,0},{41,179,98,51},{59,178,385,40},{70,177,424,25,0}},
        {19,{35,166,289,8,0},{49,220,129,51},{67,222,385,40},{78,221,424,25,0}},
        {19,{43,166,289,8,0},{57,261,160,51},{75,266,385,40},{86,265,424,25,0}},
        {19,{51,166,289,8,0},{65,302,98,51},{83,310,385,40},{94,309,424,25,0}},
        {16,{37,95,128,6,0},{42,95,122,51.52},{47,95,120,46},{59,95,110,36.8,0}},
        {16,{63,290,192,6,0},{68,290,186,58.24},{73,290,184,52},{85,290,174,41.6,0}}
    }},
    {name="BarrelDash",place="Bellgate",line="Fresh produce. No brakes.",reply="The guards need a faster lunch.",seconds=6,poster=45,tracks={
        {30,{7,28,90,4,0},{17,11,119,18},{39,38,208,10.8,0}},
        {30,{15,155,113,4,0},{25,138,142,22},{47,165,231,13.2,0}},
        {30,{23,282,136,4,0},{33,265,165,26},{55,292,254,15.6,0}},
        {30,{31,102,159,4,0},{41,85,188,18},{63,112,277,10.8,0}},
        {30,{39,229,182,4,0},{49,212,211,22},{71,239,300,13.2,0}},
        {30,{47,49,205,4,0},{57,32,234,26},{79,59,323,15.6,0}},
        {30,{55,176,228,4,0},{65,159,257,18},{87,186,346,10.8,0}},
        {7,{0,74,193,106},{18,167,297,121},{36,235,196,126},{57,188,348,129},{68,117,365,104},{88,81,263,100},{100,74,193,106}},
        {47,{0,74,240,102},{18,167,350,118},{36,235,251,124},{57,188,391,112},{68,117,406,101},{88,81,307,98},{100,74,240,102}},
        {27,{29,173,153,6,0},{34,173,147,59.36},{39,173,145,53},{51,173,135,42.4,0}},
        {25,{56,190,365,4,0},{63,245.3,327.17,61},{74,255.25,347.17,42.7,0}},
        {25,{56,190,365,4,0},{63,250.41,393.97,61},{74,261.29,413.97,42.7,0}},
        {25,{56,190,365,4,0},{63,195.11,431.8,61},{74,196.03,451.8,42.7,0}},
        {25,{56,190,365,4,0},{63,134.7,402.83,61},{74,124.75,422.83,42.7,0}},
        {25,{56,190,365,4,0},{63,129.59,336.03,61},{74,118.71,356.03,42.7,0}},
        {25,{56,190,365,4,0},{63,184.89,298.2,61},{74,183.97,318.2,42.7,0}}
    }},
    {name="AirMail",place="Menethil Harbor",line="Your parcel is out for delivery. So am I.",reply="Marked as delivered. To the sea.",seconds=5.8,poster=42,tracks={
        {45,{0,190,321,108},{22,181,304,108},{53,182,167,102},{64,189,223,100},{73,174,402,89},{85,179,351,101},{100,190,321,108}},
        {5,{0,207,244,177},{22,200,223,176},{53,200,95,163},{65,267,141,143},{81,185,222,170},{100,207,244,177}},
        {29,{71,171,369,4,0},{78,220.52,335.12,32},{89,229.43,355.12,22.4,0}},
        {29,{71,171,369,4,0},{78,218.52,405.63,32},{89,227.08,425.63,22.4,0}},
        {29,{71,171,369,4,0},{78,150.85,425.52,32},{89,147.22,445.52,22.4,0}},
        {29,{71,171,369,4,0},{78,111.02,367.3,32},{89,100.23,387.3,22.4,0}},
        {29,{71,171,369,4,0},{78,154.08,311.43,32},{89,151.04,331.43,22.4,0}},
        {27,{68,253,210,6,0},{73,253,204,64.96},{78,253,202,58},{90,253,192,46.4,0}},
        {17,{23,72,164,6,0},{28,72,158,57.12},{33,72,156,51},{45,72,146,40.8,0}}
    }},
    {name="WhelpDesk",place="Blackrock Mountain",line="One toasted marshmallow. One very small dragon.",reply="Mine came with a side of smoke.",seconds=5.2,poster=55,tracks={
        {51,{0,100,386,147},{25,100,386,147},{50,100,386,147},{75,100,386,147},{100,100,386,147}},
        {4,{0,110,299,181},{25,106,292,181},{50,110,299,181},{75,114,306,181},{100,110,299,181}},
        {55,{0,257,267,103},{25,257,263,103},{50,257,267,103},{75,257,271,103},{100,257,267,103}},
        {24,{14,162,274,27,0},{28,209,269,76},{53,247,251,158},{61,238,269,90,0}},
        {18,{33,240,252,4,0},{40,296.12,213.6,32},{51,306.22,233.6,22.4,0}},
        {18,{33,240,252,4,0},{40,293.86,293.51,32},{51,303.55,313.51,22.4,0}},
        {18,{33,240,252,4,0},{40,217.16,316.05,32},{51,213.05,336.05,22.4,0}},
        {18,{33,240,252,4,0},{40,172.03,250.07,32},{51,159.79,270.07,22.4,0}},
        {18,{33,240,252,4,0},{40,220.83,186.76,32},{51,217.38,206.76,22.4,0}},
        {25,{59,257,249,6,0},{64,257,243,125.44},{69,257,241,112},{94,260,152,89.6,0}},
        {26,{68,118,167,6,0},{73,118,161,59.36},{78,118,159,53},{94,118,149,42.4,0}}
    }},
    {name="GraveMistake",place="Duskwood",line="The run back was faster in the brochure.",reply="Try turning it off and haunting it again.",seconds=6.6,poster=40,tracks={
        {2,{0,178,212,194},{25,198,190,194},{50,178,212,194},{75,158,234,194},{100,178,212,194}},
        {21,{0,64,358,68},{26,169,415,76},{44,293,346,65},{69,210,305,49},{100,64,358,68}},
        {21,{0,99,371,53},{24,195,410,62},{44,299,320,54},{69,185,310,50},{100,99,371,53}},
        {26,{32,270,157,6,0},{37,270,151,67.2},{42,270,149,60},{72,270,139,48,0}},
        {18,{7,28,90,4,0},{17,11,119,18},{39,38,208,10.8,0}},
        {18,{21,155,113,4,0},{31,138,142,22},{53,165,231,13.2,0}},
        {18,{35,282,136,4,0},{45,265,165,26},{67,292,254,15.6,0}},
        {18,{49,102,159,4,0},{59,85,188,18},{81,112,277,10.8,0}}
    }},
    {name="PortalPaws",place="Mage Quarter",line="My familiar keeps using both ends of the shortcut.",reply="Now put a box beside each portal.",seconds=5.9,poster=47,tracks={
        {35,{0,104,339,182},{12,104,339,146},{23,104,339,217},{34,104,339,139},{60,104,339,160},{76,104,339,210},{86,104,339,149},{100,104,339,182}},
        {35,{0,241,176,142},{20,241,176,165},{32,241,176,219},{45,241,176,179},{64,241,176,133},{85,241,176,163},{100,241,176,142}},
        {12,{0,104,309,157},{10,116,255,183},{18,105,324,110},{23,104,339,20,0},{25,241,176,20,0},{36,241,150,172},{45,215,185,161},{55,175,137,177},{65,126,206,186},{76,104,339,42,0.5},{85,103,280,175},{92,100,334,147},{100,104,309,157}},
        {18,{17,104,339,4,0},{24,171.68,292.7,40},{35,183.86,312.7,28,0}},
        {18,{17,104,339,4,0},{24,150.3,406.68,40},{35,158.63,426.68,28,0}},
        {18,{17,104,339,4,0},{24,36.32,385.3,40},{35,24.14,405.3,28,0}},
        {18,{17,104,339,4,0},{24,57.7,271.32,40},{35,49.37,291.32,28,0}},
        {18,{25,241,176,4,0},{32,311.98,127.44,40},{43,324.76,147.44,28,0}},
        {18,{25,241,176,4,0},{32,289.56,246.98,40},{43,298.3,266.98,28,0}},
        {18,{25,241,176,4,0},{32,170.02,224.56,40},{43,157.24,244.56,28,0}},
        {18,{25,241,176,4,0},{32,192.44,105.02,40},{43,183.7,125.02,28,0}},
        {17,{39,125,161,6,0},{44,125,155,61.6},{49,125,153,55},{59,125,143,44,0}},
        {18,{70,104,339,4,0},{77,174.15,291.01,40},{88,186.78,311.01,28,0}},
        {18,{70,104,339,4,0},{77,151.99,409.15,40},{88,160.63,429.15,28,0}},
        {18,{70,104,339,4,0},{77,33.85,386.99,40},{88,21.22,406.99,28,0}},
        {18,{70,104,339,4,0},{77,56.01,268.85,40},{88,47.37,288.85,28,0}}
    }},
    {name="Oakward",place="Teldrassil",line="First date. Brought flowers. Grew more flowers.",reply="He really branched out.",seconds=7.4,poster=61,tracks={
        {51,{0,137,404,199},{53,137,404,199},{63,137,404,129},{72,137,404,214},{100,137,404,199}},
        {3,{0,137,297,229},{16,137,304,210},{26,137,296,232},{37,137,301,220},{48,137,291,241},{55,137,304,212},{63,137,262,245},{72,137,302,219},{78,137,292,240},{100,137,297,229}},
        {38,{16,205,220,9,0},{20,205,210,80},{22,205,220,64},{55,205,229,61},{63,205,181,73},{72,205,225,68},{78,205,214,70},{84,205,164,17,0}},
        {38,{32,137,188,9,0},{36,137,178,80},{38,137,188,64},{55,137,197,61},{63,137,149,73},{72,137,193,68},{78,137,182,70},{88,137,132,17,0}},
        {38,{48,69,220,9,0},{52,69,210,80},{54,69,220,64},{55,69,229,61},{63,69,181,73},{72,69,225,68},{78,69,214,70},{92,69,164,17,0}},
        {14,{0,258,302,105},{10,244,177,102},{16,205,214,75},{24,178,124,95},{32,137,180,74},{40,79,141,98},{48,69,211,77},{56,65,117,101},{64,198,104,94},{74,260,233,112},{82,261,282,99},{90,252,251,107},{100,258,302,105}},
        {17,{70,246,156,6,0},{75,246,150,85.12},{80,246,148,76},{99,261,103,60.8,0}}
    }},
    {name="FlightFee",place="The Hinterlands",line="One carry-on. The rest is now weather.",reply="That was my good boot.",seconds=5.6,poster=51,tracks={
        {52,{0,105,165,161},{25,52,165,161,0},{30,307,165,161,0},{65,207,165,161},{100,105,165,161}},
        {13,{0,111,193,185},{13,147,164,201},{24,170,195,198},{36,189,158,205},{46,205,193,189},{57,217,151,199},{67,215,196,187},{76,188,150,207},{88,137,170,194},{100,111,193,185}},
        {47,{0,111,269,90},{13,147,245,90},{24,170,276,90},{36,189,242,90},{46,205,270,90},{57,217,232,90},{67,215,272,95},{76,207,351,99},{84,196,429,85,0},{89,135,235,26,0},{100,111,269,90}},
        {21,{15,144,244,26,0},{21,132,289,74},{31,94,362,93},{40,64,438,64,0}},
        {40,{30,175,255,25,0},{37,154,293,68},{46,142,365,88},{55,127,438,65,0}},
        {32,{47,205,266,25,0},{54,238,301,75},{62,257,362,89},{71,269,438,65,0}},
        {27,{17,65,170,6,0},{22,65,164,62.72},{27,65,162,56},{48,65,152,44.8,0}},
        {26,{68,275,128,6,0},{73,275,122,68.32},{78,275,120,61},{97,275,110,48.8,0}}
    }},
    {name="FuseIssues",place="Tanaris",line="Field test number 42. Field now missing.",reply="He found a second field.",seconds=4.9,poster=53,tracks={
        {51,{0,174,404,203},{25,174,404,203},{50,174,404,203},{75,174,404,203},{100,174,404,203}},
        {7,{0,167,310,182},{25,167,300,182},{50,167,310,182},{75,167,320,182},{100,167,310,182}},
        {33,{0,279,203,72},{25,279,192,72},{50,279,203,72},{75,279,214,72},{100,279,203,72}},
        {24,{0,123,177,32},{34,126,172,60},{46,128,163,81},{51,147,211,21,0},{89,118,180,21,0},{100,123,177,32}},
        {25,{48,168,289,4,0},{55,248.88,233.67,109},{66,263.44,253.67,76.3,0}},
        {25,{48,168,289,4,0},{55,261.69,317.74,109},{66,278.56,337.74,76.3,0}},
        {25,{48,168,289,4,0},{55,203.95,380.17,109},{66,210.42,400.17,76.3,0}},
        {25,{48,168,289,4,0},{55,119.14,373.95,109},{66,110.34,393.95,76.3,0}},
        {25,{48,168,289,4,0},{55,71.12,303.76,109},{66,53.68,323.76,76.3,0}},
        {25,{48,168,289,4,0},{55,96.05,222.46,109},{66,83.1,242.46,76.3,0}},
        {25,{48,168,289,4,0},{55,175.17,191.26,109},{66,176.46,211.26,76.3,0}},
        {18,{50,168,290,4,0},{57,282.72,211.51,32},{68,303.37,231.51,22.4,0}},
        {18,{50,168,290,4,0},{57,293.33,350.11,32},{68,315.89,370.11,22.4,0}},
        {18,{50,168,290,4,0},{57,178.61,428.59,32},{68,180.52,448.59,22.4,0}},
        {18,{50,168,290,4,0},{57,53.28,368.49,32},{68,32.63,388.49,22.4,0}},
        {18,{50,168,290,4,0},{57,42.67,229.89,32},{68,20.11,249.89,22.4,0}},
        {18,{50,168,290,4,0},{57,157.39,151.41,32},{68,155.48,171.41,22.4,0}},
        {26,{68,131,171,6,0},{73,131,165,72.8},{78,131,163,65},{97,131,153,52,0}}
    }},
    {name="BearEssentials",place="Moonglade",line="Fishing level one. Confidence level three hundred.",reply="Teach a fish to bear.",seconds=6.3,poster=49,tracks={
        {6,{0,117,283,196},{25,117,275,196},{50,117,283,196},{75,117,291,196},{100,117,283,196}},
        {29,{0,174,376,66},{25,209,373,66},{50,174,376,66},{75,139,379,66},{100,174,376,66}},
        {20,{0,248,381,47,0},{20,246,349,93},{43,214,141,138},{50,185,133,125},{70,122,249,69},{78,138,325,28,0}},
        {29,{17,249,341,4,0},{24,308.42,300.35,32},{35,319.12,320.35,22.4,0}},
        {29,{17,249,341,4,0},{24,306.03,384.95,32},{35,316.29,404.95,22.4,0}},
        {29,{17,249,341,4,0},{24,224.82,408.82,32},{35,220.47,428.82,22.4,0}},
        {29,{17,249,341,4,0},{24,177.03,338.96,32},{35,164.07,358.96,22.4,0}},
        {29,{17,249,341,4,0},{24,228.7,271.92,32},{35,225.04,291.92,22.4,0}},
        {17,{67,197,186,6,0},{72,197,180,85.12},{77,197,178,76},{96,197,168,60.8,0}},
        {27,{28,78,141,6,0},{33,78,135,53.76},{38,78,133,48},{50,78,123,38.4,0}}
    }},
    {name="EscortService",place="The Barrens",line="Quest timer says hurry. My escort says scenery.",reply="We left on Tuesday.",seconds=8.2,poster=60,tracks={
        {10,{0,78,320,153},{36,112,320,155},{58,129,311,160},{86,275,320,148},{93,305,317,124,0},{94,76,319,135,0},{100,78,320,153}},
        {21,{41,111,358,6,0},{46,111,352,87.36},{51,111,350,78},{75,215,369,62.4,0}},
        {25,{61,81,309,4,0},{68,122.27,280.77,47},{79,129.69,300.77,32.9,0}},
        {25,{61,81,309,4,0},{68,109.23,350.27,47},{79,114.31,370.27,32.9,0}},
        {25,{61,81,309,4,0},{68,39.73,337.23,47},{79,32.31,357.23,32.9,0}},
        {25,{61,81,309,4,0},{68,52.77,267.73,47},{79,47.69,287.73,32.9,0}},
        {27,{55,233,261,6,0},{60,233,255,60.48},{65,233,253,54},{81,233,243,43.2,0}},
        {22,{0,218,132,78},{25,218,127,78},{50,218,132,78},{75,218,137,78},{100,218,132,78}}
    }},
    {name="HammerTime",place="Ironforge",line="Two stacks of ore. One perfectly tiny sword.",reply="At least the repair bill is small.",seconds=4.3,poster=64,tracks={
        {51,{0,180,413,186},{25,180,413,186},{50,180,413,186},{75,180,413,186},{100,180,413,186}},
        {8,{0,180,337,160},{25,180,335,160},{50,180,337,160},{75,180,339,160},{100,180,337,160}},
        {22,{0,132,216,137},{20,105,130,146},{31,157,277,156},{38,130,210,143},{58,96,159,132},{100,132,216,137}},
        {18,{30,173,277,4,0},{37,247.28,226.18,44},{48,260.65,246.18,30.8,0}},
        {18,{30,173,277,4,0},{37,254.15,315.92,44},{48,268.76,335.92,30.8,0}},
        {18,{30,173,277,4,0},{37,179.87,366.74,44},{48,181.11,386.74,30.8,0}},
        {18,{30,173,277,4,0},{37,98.72,327.82,44},{48,85.35,347.82,30.8,0}},
        {18,{30,173,277,4,0},{37,91.85,238.08,44},{48,77.24,258.08,30.8,0}},
        {18,{30,173,277,4,0},{37,166.13,187.26,44},{48,164.89,207.26,30.8,0}},
        {41,{32,185,270,4,0},{45,196,181,84},{70,190,200,69},{89,192,263,16,0}},
        {16,{54,263,172,6,0},{59,263,166,64.96},{64,263,164,58},{83,263,154,46.4,0}}
    }},
    {name="RollModel",place="Silithus",line="Rolled a one. I have seen the void and it laughed.",reply="The eye was the only witness.",seconds=5.1,poster=75,tracks={
        {11,{0,176,199,192},{25,192,183,192},{50,176,199,192},{75,160,215,192},{100,176,199,192}},
        {43,{0,68,389,78},{18,145,336,106},{32,230,374,99},{48,188,307,114},{63,176,368,107},{80,173,369,107},{100,68,389,78}},
        {18,{60,176,355,4,0},{67,250.28,304.18,32},{78,263.65,324.18,22.4,0}},
        {18,{60,176,355,4,0},{67,247.28,409.94,32},{78,260.12,429.94,22.4,0}},
        {18,{60,176,355,4,0},{67,145.78,439.77,32},{78,140.34,459.77,22.4,0}},
        {18,{60,176,355,4,0},{67,86.04,352.45,32},{78,69.84,372.45,22.4,0}},
        {18,{60,176,355,4,0},{67,150.62,268.65,32},{78,146.06,288.65,22.4,0}},
        {26,{68,289,185,6,0},{73,289,179,72.8},{78,289,177,65},{96,289,167,52,0}}
    }},
    {name="CapClub",place="Darkshore",line="After hours at the mushroom circle. No cover, just caps.",reply="Invite me to the spore afterparty.",seconds=4.4,poster=52,tracks={
        {32,{0,78,337,133},{14,78,235,160},{40,78,337,133},{55,78,224,151},{88,78,337,133},{100,78,337,133}},
        {32,{0,175,337,133},{20,175,203,160},{40,175,337,133},{61,175,224,151},{88,175,337,133},{100,175,337,133}},
        {32,{0,270,337,133},{26,270,235,160},{40,270,337,133},{67,270,224,151},{88,270,337,133},{100,270,337,133}},
        {31,{5,74,154,6,0},{10,74,148,72.8},{15,74,146,65},{44,94,89,52,0}},
        {31,{21,176,154,6,0},{26,176,148,72.8},{31,176,146,65},{60,196,89,52,0}},
        {31,{37,265,154,6,0},{42,265,148,72.8},{47,265,146,65},{76,285,89,52,0}},
        {16,{67,183,258,4,0},{74,265.53,201.54,32},{85,280.39,221.54,22.4,0}},
        {16,{67,183,258,4,0},{74,262.2,319.05,32},{85,276.46,339.05,22.4,0}},
        {16,{67,183,258,4,0},{74,149.42,352.19,32},{85,143.37,372.19,22.4,0}},
        {16,{67,183,258,4,0},{74,83.04,255.17,32},{85,65.05,275.17,22.4,0}},
        {16,{67,183,258,4,0},{74,154.8,162.06,32},{85,149.73,182.06,22.4,0}}
    }},
    {name="RaidBrunch",place="Molten Core",line="The floor is lava. Breakfast is ready.",reply="Free range. Very short range.",seconds=6.9,poster=55,tracks={
        {24,{0,94,345,120},{25,103,331,120},{50,94,345,120},{75,85,359,120},{100,94,345,120}},
        {24,{0,189,345,120},{25,198,331,120},{50,189,345,120},{75,180,359,120},{100,189,345,120}},
        {24,{0,273,345,120},{25,282,331,120},{50,273,345,120},{75,264,359,120},{100,273,345,120}},
        {23,{0,183,181,78},{21,183,254,142},{40,181,196,125},{48,183,256,12,0},{88,180,257,9,0},{100,183,181,78}},
        {49,{43,183,246,6,0},{55,180,174,149},{79,182,238,148},{89,179,212,33,0}},
        {25,{42,179,242,4,0},{49,243.38,197.96,60},{60,254.96,217.96,42,0}},
        {25,{42,179,242,4,0},{49,249.33,275.73,60},{60,261.99,295.73,42,0}},
        {25,{42,179,242,4,0},{49,184.95,319.77,60},{60,186.03,339.77,42,0}},
        {25,{42,179,242,4,0},{49,114.62,286.04,60},{60,103.04,306.04,42,0}},
        {25,{42,179,242,4,0},{49,108.67,208.27,60},{60,96.01,228.27,42,0}},
        {25,{42,179,242,4,0},{49,173.05,164.23,60},{60,171.97,184.23,42,0}},
        {27,{60,282,177,6,0},{65,282,171,64.96},{70,282,169,58},{92,282,159,46.4,0}}
    }},
    {name="SnowRefund",place="Alterac Valley",line="The snowball fight got a little woolly.",reply="That scarf was a player.",seconds=5.7,poster=65,tracks={
        {30,{7,28,90,4,0},{17,11,119,18},{39,38,208,10.8,0}},
        {30,{15,155,113,4,0},{25,138,142,22},{47,165,231,13.2,0}},
        {30,{23,282,136,4,0},{33,265,165,26},{55,292,254,15.6,0}},
        {30,{31,102,159,4,0},{41,85,188,18},{63,112,277,10.8,0}},
        {30,{39,229,182,4,0},{49,212,211,22},{71,239,300,13.2,0}},
        {30,{47,49,205,4,0},{57,32,234,26},{79,59,323,15.6,0}},
        {30,{55,176,228,4,0},{65,159,257,18},{87,186,346,10.8,0}},
        {1,{0,176,320,197},{25,176,312,197},{50,176,320,197},{75,176,328,197},{100,176,320,197}},
        {56,{6,42,134,65,0},{12,83,161,88},{26,182,289,81},{29,176,278,95,0}},
        {56,{29,42,134,65,0},{35,83,161,88},{49,182,289,81},{52,176,278,95,0}},
        {56,{52,42,134,65,0},{58,83,161,88},{72,182,289,81},{75,176,278,95,0}},
        {25,{70,177,277,4,0},{77,261.18,219.41,71},{88,276.34,239.41,49.7,0}},
        {25,{70,177,277,4,0},{77,268.97,321.11,71},{88,285.52,341.11,49.7,0}},
        {25,{70,177,277,4,0},{77,184.79,378.7,71},{88,186.19,398.7,49.7,0}},
        {25,{70,177,277,4,0},{77,92.82,334.59,71},{88,77.66,354.59,49.7,0}},
        {25,{70,177,277,4,0},{77,85.03,232.89,71},{88,68.48,252.89,49.7,0}},
        {25,{70,177,277,4,0},{77,169.21,175.3,71},{88,167.81,195.3,49.7,0}},
        {26,{30,259,163,6,0},{35,259,157,78.4},{40,259,155,70},{58,259,145,56,0}}
    }},
    {name="InboxFull",place="Stormwind",line="Thank you for contacting support. You are parcel 847.",reply="Please hold. Forever.",seconds=6.1,poster=63,tracks={
        {9,{0,175,327,200},{25,175,320,200},{50,175,327,200},{75,175,334,200},{100,175,327,200}},
        {45,{4,65,89,36,0},{16,124,145,83},{33,167,294,71},{39,166,297,8,0}},
        {45,{13,111,89,36,0},{25,148,145,83},{42,170,294,71},{48,166,297,8,0}},
        {45,{22,157,89,36,0},{34,172,145,83},{51,173,294,71},{57,166,297,8,0}},
        {45,{31,203,89,36,0},{43,196,145,83},{60,176,294,71},{66,166,297,8,0}},
        {45,{40,249,89,36,0},{52,220,145,83},{69,179,294,71},{75,166,297,8,0}},
        {45,{49,295,89,36,0},{61,244,145,83},{78,182,294,71},{84,166,297,8,0}},
        {27,{66,277,201,6,0},{71,277,195,80.64},{76,277,193,72},{98,277,183,57.6,0}},
        {19,{80,169,278,4,0},{87,238.33,230.57,45},{98,250.81,250.57,31.5,0}},
        {19,{80,169,278,4,0},{87,235.53,329.28,45},{98,247.51,349.28,31.5,0}},
        {19,{80,169,278,4,0},{87,140.79,357.12,45},{98,135.71,377.12,31.5,0}},
        {19,{80,169,278,4,0},{87,85.03,275.62,45},{98,69.92,295.62,31.5,0}},
        {19,{80,169,278,4,0},{87,145.32,197.41,45},{98,141.05,217.41,31.5,0}}
    }},
    {name="PeelDealer",place="Tel'Abim",line="Local fruit discovers flight mode. Warranty void.",reply="I ordered a phone. It grew a tree.",seconds=7.7,poster=53,tracks={
        {15,{0,157,279,213},{25,178,255,213},{50,157,279,213},{75,136,303,213},{100,157,279,213}},
        {4,{0,237,391,133},{25,222,356,141},{54,232,221,170},{72,132,356,147},{100,237,391,133}},
        {18,{43,162,217,4,0},{50,256.91,152.07,32},{61,274,172.07,22.4,0}},
        {18,{43,162,217,4,0},{50,271.95,250.72,32},{61,291.74,270.72,22.4,0}},
        {18,{43,162,217,4,0},{50,204.19,323.98,32},{61,211.78,343.98,22.4,0}},
        {18,{43,162,217,4,0},{50,104.66,316.68,32},{61,94.34,336.68,22.4,0}},
        {18,{43,162,217,4,0},{50,48.31,234.32,32},{61,27.85,254.32,22.4,0}},
        {18,{43,162,217,4,0},{50,77.57,138.92,32},{61,62.38,158.92,22.4,0}},
        {18,{43,162,217,4,0},{50,170.41,102.31,32},{61,171.92,122.31,22.4,0}},
        {42,{45,156,112,6,0},{50,156,106,92.96},{55,156,104,83},{80,156,94,66.4,0}},
        {17,{75,95,220,6,0},{80,95,214,61.6},{85,95,212,55},{97,95,202,44,0}}
    }}
}
-- END CLIPS
end

-- The old app key is a compatibility alias for saved routes and /ipeel wartalk.
local _,P=...
local F=P.Phone
local path=P.media.."WarTalk\\"
local art=P.media.."KekTok\\"
local cast,props=path.."Cast.tga",path.."Props.tga"
local here,filter,seconds,slide=1,nil,0,0
local liked,saved,following={},{},{}
local paused,comments,override,lastTap,burst=false,false,false,nil,false
local coral,aqua="ff3869","43f2df"

-- The cast is fictional. Nothing in this player uses a roster or sends chat.
local chatter={
    {"Finally, a chef with a well-rounded hat.","I ordered the short stack."},
    {"That exhaust just purred at me.","My mount has the same warranty."},
    {"Does it work on repair bills?","Blink twice if you can read this."},
    {"That turn cost three cabbages.","The watch is now hiring runners."},
    {"Fragile is a school of magic.","Was the postage refundable?"},
    {"My guild calls that medium rare.","The fire resist boots were for dessert."},
    {"How far to the nearest spirit healer?","You passed your body two turns ago."},
    {"Two portals. Still only one cat.","Try shaking the treat bag."},
    {"I think the forest likes you.","Never date a restoration druid in spring."},
    {"Is landing included in the fare?","My bag got there before I did."},
    {"Engineering skill increased by one.","I can see my tent from here."},
    {"The fish just rolled need.","Nice catch. Can I have my boot back?"},
    {"He's been walking since Tuesday.","Stop picking flowers, we're on a timer."},
    {"It looks bigger in the auction listing.","Fits a very small hero."},
    {"At least the dice are consistent.","The belt was for my off spec."},
    {"This place has a very strict dress cap.","Save me a spot by the glowing one."},
    {"Can I get mine a little less heroic?","Our healer brought orange juice."},
    {"Was that our tank?","Please return the scarf by reset."},
    {"Have you tried opening another ticket?","I got promoted to parcel 846."},
    {"My charger just sprouted leaves.","Is it ripe for an upgrade yet?"}
}
local tags={"#TavernTok","#GoblinGarage","#AskAnAlchemist","#CityWatch","#AirMail","#DragonChef",
    "#GhostWalk","#PortalPets","#DruidLife","#FlightPath","#Engineering","#GoneFishing",
    "#EscortQuest","#Blacksmithing","#RollNeed","#SporeClub","#RaidBreakfast","#SnowDay","#MailRoom","#TelAbim"}
local likes={1842,7123,4118,9352,502,6510,1240,871,220,974,8310,203,1544,801,991,1510,332,612,1934,129}
-- Feed position is independent of the numbered film pages, scenery and portraits.
-- The original twenty entries stay in their generator's order, after the premieres.
local function loadClips()
    if clips then return end
    loadOriginals()
    local archive=clips
    clips={
        {film=5,avatar=0,seconds=6,poster=50,name="CaptainVolley",place="Booty Bay",
            line="Who swapped my football for a cannonball?",reply="That went straight through the net.",
            tag="#DeckLeague",likes=3841,chatter={"The referee just jumped ship.","Is the plank in play?"}},
        {film=6,avatar=1,seconds=6,poster=50,name="GearFever",place="Tinker Town",
            line="Chat rolled need on my heart.",reply="Is it soulbound yet?",
            tag="#HeartOfGold",likes=8724,chatter={"Our tank wants to know if it stacks.","That sparkle just pulled the boss."}},
        {film=7,avatar=2,seconds=6,poster=67,name="NightGrind",place="Gadgetzan",
            line="Four wheels. One rail. No hearthstone.",reply="Who enchanted those wheels?",
            tag="#MidnightGrind",likes=6935,chatter={"The stairs were right there.","That landing needs a slow replay."}},
    }
    local films={FlipWhisk=1,TorqueTink=2,VialViolet=3,BarrelDash=4}
    for i,clip in ipairs(archive) do
        clip.film=films[clip.name]
        if clip.film then clip.mark=11+clip.film else clip.scenery=i end
        clip.chatter,clip.tag,clip.likes=chatter[i],tags[i],likes[i]
        clips[#clips+1]=clip
    end
end
local pages={}
local function filmPage(slot,page)
    local key=(slot-1)*9+page
    if not pages[key] then pages[key]=art..string.format("K%02d_%02d.tga",slot,page) end
    return pages[key]
end

function F:ResetKekMotion()
    override,lastTap=false,nil
end
function F:InterruptKekTap()
    lastTap=nil
end
function F:EnterKekTok()
    paused,comments,slide,burst=false,false,0,false
    self:ResetKekMotion()
end

-- Guard Radio shares the phone's app registry and control pool. This log is
-- session-only. It contains no player names, unit tokens, GUIDs or chat rows.
local function guardBadge(x,y)
    local face=F:Icon("App",x,y,70)
    face:SetVertexColor(P.rgb("102344"))
    for i,c in ipairs({"ff445f","49bdff"}) do
        local light=F:Image(x+8+(i-1)*28,y+8,26,7,F.path.."Pill.tga","ARTWORK",1)
        light:SetVertexColor(P.rgb(c))
    end
    F:Image(x+10,y+16,50,50,P.media.."Stats\\Honor.tga","ARTWORK",2)
end

do
    local reports,limit={},32
    local serial,selected,generation,dirty=0
    local classes={DRUID="Druid",HUNTER="Hunter",MAGE="Mage",PALADIN="Paladin",PRIEST="Priest",
        ROGUE="Rogue",SHAMAN="Shaman",WARLOCK="Warlock",WARRIOR="Warrior"}
    local fieldLines={
        WSG="Warsong patrol, book the suspect for grand theft life. The flag gets its own lawyer.",
        AB="Basin patrol, another unlawful eviction. A graveyard does not count as new housing.",
        DS="Island patrol, charge the suspect with piracy. No, a parrot is not required.",
        AV="Valley patrol, file this one as a cold case. Bring a shovel and two coats.",
    }
    local lines={
        "All units, one count of grand theft life. Send the spirit healer a coffee.",
        "Book the suspect for a hit and run. If they walk back, make it a hit and stroll.",
        "Dispatch to all guards, one unlawful soul removal. Check the lost and found.",
        "One more express trip to the graveyard. Check the suspect for a taxi permit.",
        "All units, a health bar has gone missing. Last seen getting shorter.",
        "Put out a warrant for disturbing the peace. Yes, even in a battleground.",
        "One count of reckless adventuring. Fine payable in gold, silver or apologies.",
        "Patrol, take a statement from the ghost. Bring someone who speaks Spirit.",
        "Send backup. One more customer for the spirit healer and no tip in sight.",
        "Watch for the suspect. We need a sketch before the next gear upgrade.",
        "One count of illegal fast travel. The passenger did not request a graveyard.",
        "Guards, open a case for aggravated PvP. Please stop rolling on the evidence.",
    }
    local function levelOf(n)
        if type(n)=="number" and n>=1 and n<=60 and n==math.floor(n) then return n end
    end
    local function describe(class,level)
        if level then return "Level "..level..(class and " "..class or "") end
        return class
    end
    local function player()
        local _,class=F:Read(UnitClass,"player")
        return describe(classes[class],levelOf(F:Read(UnitLevel,"player")))
    end
    local function stamp()
        local s=F:Read(date,"%H:%M")
        if type(s)=="string" and s:match("^%d%d:%d%d$") then return s end
    end
    function F:RecordGuardKO(match,code,n,source,class,level,single)
        if not P.mapNames[code] or not fieldLines[code] then return end
        local victim=describe(classes[class],levelOf(level))
        if n<=match.floor then
            -- Never guess which victim belongs to which slot in a batch.
            -- Only one outstanding credit can accept a late direct detail.
            if source=="Direct" and n==match.floor and match.pending then
                match.pending.source,match.pending.victim="Direct",victim
                match.pending,dirty=nil,true
            end
            return
        end
        local at,suspect=stamp(),player()
        -- Advance every serial, even if a large correction rolls older
        -- reports out of the buffer. Work per update stays bounded.
        local first=math.max(match.floor+1,n-limit+1)
        serial=serial+first-match.floor-1
        for _=first,n do
            serial=serial+1
            local slot=(serial-1)%(#lines+1)
            local line=lines[slot] or fieldLines[code]
            table.insert(reports,1,{code=code,serial=serial,at=at,
                suspect=suspect,victim=victim,line=line,source=source,received=GetTime()})
            if #reports>limit then table.remove(reports) end
        end
        match.floor=n
        match.pending=single and reports[1] or nil
        dirty=true
    end

    local function text(x,y,w,h,value,size,color,align)
        return F:Text(x,y,w,h,value,size,color,align,true)
    end
    -- The dial is decorative. It follows no chat or game radio channels.
    local driver,signal,loading,absent,logout
    local handle,level,expires,nextCue,unavailable=nil,nil,0,0,false
    local function visible()
        return F.active and F.mode=="awake" and F.app=="radio" and P.db.hudEnabled
            and F.body:IsVisible() and not F.cover:IsShown() and not (loading or absent or logout)
    end
    local function quiet()
        local id=handle
        handle,level,nextCue=nil,nil,0
        if id and GetTime()<expires then
            local ok,result=pcall(StopSound,id)
            if not ok or (issecretvalue and issecretvalue(result))
                or (canaccessvalue and not canaccessvalue(result)) or result==false then unavailable=true end
        end
    end
    local function static(now)
        local volume=F.db.audio
        if not P.db.sound or volume==0 or unavailable or
            type(PlaySoundFile)~="function" or type(StopSound)~="function" then
            if handle then quiet() end
            return
        end
        if handle and level~=volume then quiet() end
        if unavailable or now<nextCue then return end
        -- Short, gently gated bursts. No sound callbacks or timers survive the view.
        local file=F.path..(volume==1 and "StaticSoft.ogg" or "Static.ogg")
        local played,id=F:Read(PlaySoundFile,file,"SFX")
        if played==false then nextCue=now+5 return end
        if played~=true or type(id)~="number" or id<1 or id%1~=0 then
            unavailable=true
            return
        end
        handle,level,expires,nextCue=id,volume,now+2.2,now+2.35+.39*(1+math.sin(now*3.7))
    end
    local function mark(x,y,w,h,color,alpha,z)
        local image=F:Image(x,y,w,h,F.path.."Pill.tga","ARTWORK",z)
        image:SetVertexColor(P.rgb(color))
        image:SetAlpha(alpha)
        return image
    end
    local function paint(t)
        local s=signal
        local compact=s.row~=nil
        local p=.5-.5*math.cos(t*.74)
        local peak=p*40
        local burst=compact and not selected and math.max(0,1-(GetTime()-s.row.received)/1.35) or 0
        if P.db.reduce then burst=0 end
        for i=0,40 do
            local a=math.max(0,1-math.abs(peak-i)/8)
            local noise=.5+.29*math.sin(i*2.4+t*7)+.21*math.cos(i*1.13-t*11)
            local echo=.5+.5*math.sin(i*.41-t*2)
            local gain=.12+.26*echo+.48*a+.14*burst
            local h=4+math.floor((compact and 45 or 144)*gain*(.36+.64*noise))
            s.bars[i]:SetSize(4,h)
            s.bars[i]:SetAlpha(.62+.18*noise+.2*a)
            if not compact then
                local halo=math.min(150,h+12+30*a)
                s.halo[i]:SetSize(8,halo)
                s.halo[i]:SetAlpha(.07+.19*a)
            end
        end
        s.led:SetAlpha(.76+.24*math.sin(t*3.1))
        if not compact then
            local station=math.min(4,1+math.floor(4*p))
            local x=28+math.floor(320*p)
            P.at(s.glass,x-9,285,18,40)
            P.at(s.needle,x-2,285,4,40)
            if station~=s.station then
                s.station=station
                P.FitPhone(s.name,P.mapNames[P.order[station]],24,true)
                for i=1,4 do s.labels[i]:SetTextColor(P.rgb(i==station and "ffd47a" or "91afcf")) end
            end
        end
    end
    local function suspend()
        driver:SetScript("OnUpdate",nil)
        quiet()
    end
    local function sweep(frame,dt)
        frame.elapsed=frame.elapsed+dt
        if frame.elapsed<.08 then return end
        frame.elapsed=0
        if not visible() then suspend() return end
        if P.db.reduce then frame:SetScript("OnUpdate",nil) paint(0) return end
        paint(GetTime()-frame.start)
    end
    local function tune(now)
        if not visible() then
            if handle or driver:GetScript("OnUpdate") then suspend() end
            return
        end
        if P.db.reduce then
            if driver:GetScript("OnUpdate") then driver:SetScript("OnUpdate",nil) paint(0) end
        elseif not driver:GetScript("OnUpdate") then
            driver.elapsed=0
            driver:SetScript("OnUpdate",sweep)
        end
        static(now)
    end
    local events={"PLAYER_LEAVING_WORLD","PLAYER_ENTERING_WORLD","PLAYER_LOGOUT",
        "LOADING_SCREEN_ENABLED","LOADING_SCREEN_DISABLED"}
    local function radio(row)
        if not driver then
            -- Keep the lifetime marker independent of UIParent. It still gets
            -- OnHide if the pool is cleared during a hidden loading screen.
            driver=P.at(CreateFrame("Frame",nil,F.body),0,0,1,1)
            local lifetime=CreateFrame("Frame")
            F.pool.GuardRadio={driver,lifetime}
            driver:SetScript("OnEvent",function(_,event)
                if event=="PLAYER_LOGOUT" then logout=true
                elseif event=="PLAYER_LEAVING_WORLD" then absent=true
                elseif event=="PLAYER_ENTERING_WORLD" then absent=false
                else loading=event=="LOADING_SCREEN_ENABLED" end
                if not visible() then suspend() end
            end)
            driver:SetScript("OnHide",function()
                driver:SetScript("OnUpdate",nil)
                if not visible() then quiet() end
            end)
            lifetime:SetScript("OnHide",function()
                if F.app~="radio" or F.mode~="awake" then
                    suspend()
                    for _,name in ipairs(events) do pcall(driver.UnregisterEvent,driver,name) end
                    signal,loading,absent=nil,nil,nil
                end
            end)
            F.root:HookScript("OnHide",suspend)
            F.cover:HookScript("OnShow",suspend)
        end
        if not signal then
            driver.start=GetTime()
            for _,name in ipairs(events) do pcall(driver.RegisterEvent,driver,name) end
        end
        F.pool.GuardRadio.used=2
        F.pool.GuardRadio[2]:Show()
        driver:Show()
        local s={bars={},halo={},row=row,labels={}}
        signal=s
        F:Box(8,86,360,row and 94 or 340,"091c32",.98)
        s.led=mark(25,104,10,10,"5af3dc",1)
        text(44,94,157,28,row and (selected and "PLAYBACK" or "LAST DISPATCH") or "STANDBY",15,"82e4ff")
        text(205,94,143,28,row and ("#"..row.serial..(row.at and "   "..row.at or "")) or "AZEROTH",15,"fff1c4","RIGHT")
        if not row then
            for i=0,4 do mark(28,138+36*i,320,1,"4b97c5",.33,-2) end
            for i=0,8 do mark(28+i*40,138,1,144,"4b97c5",.26,-2) end
            for i=0,40 do
                local h=i%10==0 and 24 or i%5==0 and 16 or 8
                mark(27+i*8,314-h,2,h,"a8d9ec",.68)
            end
            s.glass=mark(0,285,18,40,"ffc25c",.21,1)
            s.needle=mark(0,285,4,40,"ffca68",1,2)
            for i=1,4 do
                s.labels[i]=text(28+(i-1)*80,321,80,29,"CH 0"..i,15,"91afcf","CENTER")
            end
            s.name=text(20,359,336,43,"",24,"effaff","CENTER")
            text(12,452,352,43,"All quiet on the air",26,F.fg,"CENTER")
            text(31,499,314,67,"Your next personal killing blow in a battleground opens a case.",17,F.dim,"CENTER")
            text(9,589,358,36,"Only you can see these reports.",15,F.dim,"CENTER")
        end
        -- Anchor once so the bars only change dimensions and opacity per sample.
        local function bar(i,width,tint,alpha,z)
            local b=mark(0,0,width,4,tint,alpha,z)
            b:ClearAllPoints()
            b:SetPoint("CENTER",F.body,"TOPLEFT",28+8*i,row and -145 or -210)
            return b
        end
        for i=0,40 do
            local tint=i<19 and "ff6787" or i<22 and "ffdb92" or "56deff"
            if not row then s.halo[i]=bar(i,8,tint,.14,-1) end
            s.bars[i]=bar(i,4,tint,1)
        end
        paint(P.db.reduce and 0 or GetTime()-driver.start)
        tune(GetTime())
    end
    local function index()
        if selected then
            for i,row in ipairs(reports) do if row==selected then return i end end
            selected=nil
        end
        return 1
    end
    local function control(x,label,to,enabled,primary)
        -- A KO can arrive between painting the controls and releasing one.
        local target=reports[to]
        local b=F:Button(x,551,112,50,label,function()
            selected=not primary and target~=reports[1] and target or nil
            F:Refresh()
        end,
            primary and "1464c9" or F.card,primary and "ffffff" or F.fg,16,true)
        if not enabled then
            b:Disable()
            b.face:SetVertexColor(P.rgb(F.card))
            b:SetAlpha(.82)
            b.caption:SetTextColor(P.rgb(F.dim))
        end
        return b
    end
    F:Register("radio",function(self)
        if generation~=self.generation-1 then selected=nil end
        generation,dirty=self.generation,nil
        self:Title("Guard Radio",function() selected=nil self:Open("media") end,true)
        guardBadge(12,5)
        text(94,7,266,36,"Police Scanner",26)
        text(94,40,272,30,"Tel'Abim Mobile",17,self.dim)
        local i=index()
        local row=reports[i]
        radio(row)
        if not row then return end

        self:Box(8,189,360,126,"162c4f")
        self:Image(246,198,108,108,P.media..row.code..".tga")
        text(25,201,212,24,"CRIME SCENE",15,"ffce65")
        text(25,224,217,46,P.mapNames[row.code],25,"ffffff")
        text(25,271,218,28,"Killing blow  /  "..row.source,15,"c5dfff")
        text(18,327,110,29,"WANTED",15,self.accent)
        text(128,325,230,33,row.suspect and "You, "..row.suspect or "You",18,self.fg,"RIGHT")
        self:Box(19,363,338,1,self.dim,.32)
        text(18,369,110,29,"VICTIM",15,self.dim)
        text(128,367,230,33,row.victim or "Unidentified",18,self.fg,"RIGHT")
        self:Box(8,407,360,130,self.card)
        text(23,414,325,26,"GUARD DISPATCH",15,self.accent)
        text(23,439,328,88,row.line,18,self.fg)
        control(10,"Older",i+1,i<#reports)
        control(132,"Latest",1,i>1,true)
        control(254,"Newer",i-1,i>1)
        text(10,604,356,32,i.." of "..#reports.."   /   This session",15,self.dim,"CENTER")
    end)
    -- One redraw for a burst, without opening the app or stealing a draft.
    F:Tick(function(self,now)
        if not signal or self.app~="radio" then return end
        if dirty and visible() then self:Refresh() else tune(now) end
    end)
end

local folderApps={
    {"wartalk","KekTok"}, {"music","SpotiFight"},
    {"soulber","Taxi","Interface\\AddOns\\iPeel\\Apps\\Art\\soulber.tga"},
    {"doughdash","DoughDash","Interface\\AddOns\\iPeel\\Apps\\Art\\doughdash.tga"},
    {"craft","BonkBay",P.media.."Craft\\BonkBay.tga"},
    {"bank","ClamCents",P.media.."Bank\\Icon.tga"},
    {"news","Daily Crit",P.media.."News\\Icon.tga"},
    {"radio","Guard Radio",guardBadge},
}
F:Register("media",function(self)
    self:Title("Apps",nil,true)
    self:Box(16,112,344,439,"060e1a",.38)
    self:Box(16,109,344,439,"1a2d48",.90)
    self:Text(54,126,268,42,"Apps",29,self.fg,"CENTER",true)
    for i,tile in ipairs(folderApps) do
        local name,label,file=tile[1],tile[2],tile[3]
        local x,y=27+((i-1)%3)*108,180+math.floor((i-1)/3)*115
        if type(file)=="function" then file(x+18,y+5)
        elseif file then self:Image(x+18,y+5,70,70,file)
        else self:Icon(name,x+18,y+5,70) end
        self:Text(x,y+77,106,26,label,16,self.fg,"CENTER",true)
        self:Button(x,y,106,106,"",function() self:Open(name) end,false)
    end
    -- Only the exposed wallpaper dismisses the folder, including in a match.
    local function close() self:Home() end
    local function outside(x,y,w,h)
        local b=self:Button(x,y,w,h,"",close,false)
        b.folderDismiss=true
        b.shine:SetAlpha(0)
    end
    outside(0,-40,376,149)
    outside(0,548,376,163)
    outside(0,109,16,439)
    outside(360,109,16,439)
end)

local function choose(index,direction)
    here=index
    F:EnterKekTok()
    seconds=0
    slide=not P.db.reduce and direction or 0
    F:Refresh()
end
local function takeStep(direction)
    for i=1,#clips do
        local index=(here-1+i*direction)%#clips+1
        if not filter or filter[index] then
            choose(index,direction)
            return
        end
    end
    filter=nil
    F:Toast("Back to For You. The shelf is empty.")
    F:Refresh()
end

-- Clip the edge of a sprite in UV space. No mask, hidden viewport or layout
-- manager is required, and moving actors cannot cover a phone control.
local function crop(pic,id,x,y,w,alpha)
    local l,t=math.max(0,x),math.max(0,y)
    local r,b=math.min(376,x+w),math.min(640,y+w)
    if alpha<=0 or l>=r or t>=b then pic:Hide() return end
    local n=id<16 and 4 or 8
    local cell=id<16 and id or id-16
    local u,v=cell%n,math.floor(cell/n)
    P.at(pic,l,t,r-l,b-t)
    pic:SetTexCoord((u+(l-x)/w)/n,(u+(r-x)/w)/n,(v+(t-y)/w)/n,(v+(b-y)/w)/n)
    pic:SetAlpha(alpha)
    pic:Show()
end
local function pose(pic,keys,t,offset)
    if t>=keys[2][1] then
        for k=3,#keys do
            local a,b=keys[k-1],keys[k]
            if t<=b[1] then
                local u=(t-a[1])/(b[1]-a[1])
                u=u*u*(3-2*u)
                local d=a[4]+u*(b[4]-a[4])
                crop(pic,keys[1],a[2]+u*(b[2]-a[2])-d/2,a[3]+u*(b[3]-a[3])-d/2+offset,d,
                    (1-u)*(a[5] or 1)+u*(b[5] or 1))
                return
            end
        end
    end
    pic:Hide()
end
local function sprite(id,x,y,w,color)
    local pic=F:Image(x,y,w,w,id<16 and cast or props,"ARTWORK",4)
    crop(pic,id,x,y,w,1)
    if color then pic:SetVertexColor(P.rgb(color)) end
    return pic
end
local function ink(x,y,w,h,label,size,color,align)
    local f=F:Text(x,y,w,h,label,size,color or "ffffff",align)
    f:SetShadowColor(0,0,0,.78)
    f:SetShadowOffset(0,-1)
    return f
end
local function stripe(x,y,w,h,color,level)
    local bar=F:Image(x,y,w,h,F.path.."Pill.tga","ARTWORK",level or 2)
    bar:SetVertexColor(P.rgb(color))
    return bar
end
local function scroll(_,delta)
    if comments or delta==0 then return end
    F:Sound("tap")
    takeStep(delta<0 and 1 or -1)
end
local function swipe(dx,dy)
    if math.abs(dy)>math.max(24,math.abs(dx)) then takeStep(dy>0 and 1 or -1) end
end
local function tap(x,y,w,h,fn)
    local b=F:Button(x,y,w,h,"",fn,false)
    b:EnableMouseWheel(true)
    b:SetScript("OnMouseWheel",scroll)
    return b
end
local function mark(id,x,y,size,color,level)
    local p=F:Image(x,y,size,size,art.."Marks.tga","ARTWORK",level or 6)
    local u,v=id%4,math.floor(id/4)
    p:SetTexCoord(u/4,(u+1)/4,v/4,(v+1)/4)
    if color then p:SetVertexColor(P.rgb(color)) end
    return p
end
local function portrait(index,x,y,size)
    local clip=clips[index]
    mark(8,x,y,size,"ffffff",2)
    mark(8,x+2,y+2,size-4,"252034",3)
    if clip.avatar then
        local face=F:Image(x+2,y+2,size-4,size-4,art.."Creators.tga","ARTWORK",4)
        face:SetTexCoord(clip.avatar/4,(clip.avatar+1)/4,0,1)
    elseif clip.mark then
        mark(clip.mark,x+2,y+2,size-4,nil,4)
    else
        local id=0
        for _,track in ipairs(clip.tracks) do
            if track[1]<16 then id=track[1] break end
        end
        sprite(id,x+4,y+4,size-8)
    end
end
local function tab(x,w,label,collection)
    local active=filter==collection
    ink(x,6,w,38,label,active and 18 or 16,active and "ffffff" or "c8c8d2","CENTER")
    if active then stripe(x+w/2-16,45,32,3,aqua) end
    tap(x,0,w,54,function()
        lastTap=nil
        if active then return end
        if collection and not next(collection) then
            F:Toast(collection==saved and "Save a clip with the bookmark." or "Follow a creator with the plus.")
            return
        end
        filter=collection
        if not filter or filter[here] then F:Refresh() else takeStep(1) end
    end)
end
local function toggle(collection)
    lastTap=nil
    collection[here]=not collection[here] or nil
    if filter==collection and not collection[here] then takeStep(1) else F:Refresh() end
end
local function showComments(value)
    comments,lastTap=value,nil
    F:Refresh()
end
local function panel(clip)
    F:Title("KekTok",function() showComments(false) end)
    tap(0,0,376,228,function() showComments(false) end)
    local sheet=F:Image(0,224,376,416,art.."Sheet.tga","ARTWORK",1)
    sheet:SetVertexColor(.075,.07,.11)
    stripe(164,232,48,4,"777481")
    ink(58,241,260,38,"3 comments",19,"ffffff","CENTER")
    local handle=tap(0,228,306,55,function() showComments(false) end)
    handle.shine:SetAlpha(0)
    F:Swipe(handle,function(dx,dy)
        if -dy>math.max(24,math.abs(dx)) then showComments(false) end
    end)
    mark(7,326,246,25)
    tap(310,232,60,51,function() showComments(false) end)
    local words={clip.reply,clip.chatter[1],clip.chatter[2]}
    for n=1,3 do
        local index=(here+n-1)%#clips+1
        local y=292+(n-1)*96
        portrait(index,16,y+1,42)
        ink(70,y-2,281,23,"@"..clips[index].name,15,aqua)
        ink(70,y+21,286,58,words[n],17)
    end
    ink(12,589,352,30,"Local cast   /   No live chat",15,"c8c2d7","CENTER")
end
local function pressVideo()
    local now=GetTime()
    if lastTap and now>=lastTap.time and now-lastTap.time<=.30 then
        paused,override=lastTap.paused,lastTap.override
        liked[here]=true
        burst=not paused and not P.db.reduce
        lastTap=nil
    else
        lastTap={time=now,paused=paused,override=override}
        if P.db.reduce and not override then
            override,paused=true,false
        else
            paused=not paused
        end
    end
    F:Refresh()
end
local function action(y,id,label,selected,color,fn)
    mark(id,322,y+1,37,selected and color or "ffffff")
    stripe(311,y+39,58,21,"0b0819"):SetAlpha(.80)
    ink(304,y+38,72,23,label,14,"ffffff","CENTER")
    tap(306,y,69,66,fn)
end

-- Phone.clear hides every pool, but unbinds ordinary Images on every redraw.
-- Keep two background regions bound through reactions, pauses and comments.
-- Only the current clip owns them. Both are children of the same body as the veil.
local front,spare,loader
local slideTime=.19
local function releasePages()
    for _,pic in ipairs({front,spare}) do
        pic:SetAlpha(0)
        pic:SetTexture(nil)
        pic.kekFile=nil
    end
end
local function screen()
    local pool=F.pool.KekTok
    if not pool then
        loader=P.at(CreateFrame("Frame",nil,F.body),0,0,1,1)
        local matte=P.art(F.body,nil,0,0,376,640,"BACKGROUND")
        matte:SetDrawLayer("BACKGROUND",-2)
        matte:SetColorTexture(P.rgb("252034"))
        front=P.art(F.body,nil,0,0,376,640,"BACKGROUND")
        spare=P.art(F.body,nil,0,0,376,640,"BACKGROUND")
        -- This unparented frame has no art, input or update script. Its Hide
        -- still fires when the shell clears a screen under a hidden UIParent.
        local lifetime=CreateFrame("Frame")
        pool={lifetime,loader,matte,front,spare}
        F.pool.KekTok=pool
        lifetime:SetScript("OnHide",function()
            loader:SetScript("OnUpdate",nil)
            if F.app~="wartalk" or F.mode~="awake" then releasePages() end
        end)
    end
    if pool.clip~=here then
        releasePages()
        pool.clip=here
    end
    pool.used=#pool
    for i=1,pool.used do pool[i]:Show() end
end
local function prepare(file)
    if spare.kekFile==file then return end
    spare.kekFile=file
    spare.kekSince=GetTime()
    local ok,result=pcall(spare.SetTexture,spare,file)
    spare.kekFailed=not ok or (issecretvalue and issecretvalue(result)) or
        (canaccessvalue and not canaccessvalue(result)) or result==false
end
local function ready()
    if spare.kekFailed then return false end
    -- SetTexture success is not a load signal. Check the exact incoming region.
    if spare.IsObjectLoaded then return F:Read(spare.IsObjectLoaded,spare)==true end
    -- With no probe, allow at least the entry slide to load a cold request.
    return GetTime()-spare.kekSince>=slideTime
end

F:Register("wartalk",function(self)
    loadClips()
    local clip=clips[here]
    local still=P.db.reduce and not override
    self:Title("KekTok",function() self:Open("media") end)
    local film=clip.film
    -- Texture page changes and sprite Show calls can reorder equal-layer regions.
    -- Keep the scenery below the cast, the veil at zero and all controls above.
    screen()
    local playing=not (paused or still or comments or self.entered==false)
    local scenery=clip.scenery and path..string.format("%02d.tga",clip.scenery)
    local actors={}
    if not film then
        for i,keys in ipairs(clip.tracks) do
            actors[i]=self:Image(0,0,1,1,keys[1]<16 and cast or props,"ARTWORK",math.min(-1,i-9))
            actors[i]:Hide()
        end
    end
    self:Image(0,0,376,640,art.."Veil.tga","ARTWORK",0)
    local stage,progress,heart
    if comments then
        panel(clip)
    else
        self:Image(10,10,34,34,self.path.."wartalk.tga","ARTWORK",2)
        tab(48,91,"For You",nil)
        tab(139,105,"Following",following)
        tab(244,71,"Saved",saved)
        ink(315,7,59,38,here.." / "..#clips,13,"e6e4ed","CENTER")
        portrait(here,315,205,50)
        mark(8,328,245,24,following[here] and aqua or coral,5)
        mark(following[here] and 6 or 5,331,248,18,following[here] and "151227" or "ffffff")
        tap(306,205,69,68,function() toggle(following) end)
        action(280,0,liked[here] and "Liked" or tostring(clip.likes),liked[here],coral,function() toggle(liked) end)
        action(352,1,"3",false,nil,function() showComments(true) end)
        action(424,2,saved[here] and "Saved" or "Save",saved[here],"ffd650",function() toggle(saved) end)
        for n=0,1 do
            local step=n==0 and -1 or 1
            local y=508+n*54
            mark(8,322,y+4,36,"18142a",5):SetAlpha(.7)
            mark(3+n,327,y+9,26)
            tap(306,y,69,50,function() takeStep(step) end)
        end
        ink(16,445,282,29,"@"..clip.name,21)
        mark(9,15,479,18,aqua)
        ink(37,475,258,26,clip.place.."   /   "..clip.seconds.."s",15,"e4e2eb")
        ink(16,503,282,61,clip.line,18)
        ink(16,565,280,27,clip.tag,16,aqua)
        tap(6,442,292,153,function() showComments(true) end)
        ink(15,598,291,24,still and "Still frame   /   Tap to play" or
            paused and "Paused   /   Tap to play" or "Tap to pause  /  Double-tap to like  /  Swipe",14,"d4d9f1")
        stripe(14,626,348,4,"55536b")
        progress=stripe(14,626,1,4,aqua,3)
        stage=tap(0,54,300,386,pressVideo)
        stage.shine:SetAlpha(0)
        self:Swipe(stage,swipe)
        if paused or still then
            mark(8,144,190,78,"100e21",5):SetAlpha(.72)
            mark(10,162,207,44)
        elseif burst then
            heart=mark(0,158,203,54,coral)
        end
    end

    local current,previousOffset,cover
    local function paint(time,offset)
        local t=still and clip.poster or time/clip.seconds*100
        local frame=film and math.min(71,math.floor(t*72/100))
        local page=film and math.floor(frame/8)+1 or 0
        if current~=page then
            local file=scenery or filmPage(film,page)
            if front.kekFile~=file then
                prepare(file)
                if not ready() then return false end
                front,spare=spare,front
            end
        end
        if previousOffset~=offset or current~=page then
            P.at(front,0,math.max(0,offset),376,640-math.abs(offset))
            if not film then front:SetTexCoord(0,1,math.max(-offset/640,0),math.min(1,1-offset/640)) end
            previousOffset=offset
        end
        if film then
            local x,y=frame%4*256+10,math.floor(frame%8/4)*512+56
            local top,bottom=math.max(-offset/640,0),math.min(1,1-offset/640)
            front:SetTexCoord(x/1024,(x+235)/1024,(y+400*top)/1024,(y+400*bottom)/1024)
        else
            for i,keys in ipairs(clip.tracks) do pose(actors[i],keys,t,offset) end
        end
        if current~=page then
            current=page
            front:SetAlpha(1)
            spare:SetAlpha(0)
            if cover then cover:Hide() cover=nil end
            if playing and film then prepare(filmPage(film,page%9+1)) end
        end
        if progress then progress:SetWidth(math.max(1,t*3.48)) end
        seconds=time
        return true
    end
    local direction=slide
    burst=false
    slide=0
    local pending,wait=nil,0
    if not paint(seconds,56*direction) then
        pending=seconds
        if not front.kekFile then
            cover=self:Image(151,106,74,74,self.path.."wartalk.tga","BACKGROUND",-1)
        end
    end
    if self.entered==false or (not playing and not pending) then return end
    local elapsed,transition,generation,beat=0,0,self.generation,0
    local function update(button,dt)
        if generation~=self.generation or self.app~="wartalk" or not self.active or
            self.mode~="awake" or self.cover:IsShown() or self.entered==false or (playing and P.db.reduce and not override) then
            if button:GetScript("OnUpdate")==update then button:SetScript("OnUpdate",nil) end
            return
        end
        elapsed=elapsed+dt
        if elapsed<1/24 then return end
        if heart then
            beat=math.min(1,beat+elapsed/.46)
            local size=54+52*math.sin(beat*math.pi)
            P.at(heart,185-size/2,230-size/2,size,size)
            heart:SetAlpha(math.min(1,(1-beat)*2))
            if beat==1 then heart:Hide() heart=nil end
        end
        local offset=0
        if direction~=0 then
            transition=math.min(1,transition+elapsed/slideTime)
            offset=direction*56*(1-transition)^3
            if transition==1 then direction=0 end
        end
        -- A late page holds the last complete frame, including the progress bar.
        -- Give static posters a bounded load callback without starting playback.
        local target=pending or (seconds+elapsed)%clip.seconds
        if paint(target,offset) then
            pending,wait=nil,0
            if not playing then button:SetScript("OnUpdate",nil) end
        else
            wait=wait+(pending and elapsed or 0)
            pending=target
            if wait>=3 then
                button:SetScript("OnUpdate",nil)
                spare.kekFile=nil
                if playing then paused=true self:Refresh() end
            end
        end
        elapsed=0
    end
    local driver=playing and stage or loader
    driver:SetScript("OnUpdate",update)
end)
