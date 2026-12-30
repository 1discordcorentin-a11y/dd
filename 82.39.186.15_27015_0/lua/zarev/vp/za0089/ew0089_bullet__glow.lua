-- oink.industries
-- lua source: lua/zarev/vp/za0089/ew0089_bullet__glow.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local f2i = H.f2i
local floor = H.floor
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local rsq = H.rsq
local sin = H.sin
local sqrt = H.sqrt
local toint = H.toint
local trunc = H.trunc
local K, Z, A, D, W, S, SI = {}, {}
local function pre(a, d, w, s, si)
	A, D, W, S, SI = a, d, w, s, si
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40, r41
	r1 = A.LocalVecAttr[4]
	K[1] = (r1 > D[2][1])
	K[2] = (not K[1])
	if K[1] then
		r2 = W[18][2]
	else
		r2 = 0
	end
	if K[1] then
		r3 = (r2 * 5.0)
		K[3] = f2i(r3)
	else
		K[3] = 0
	end
	K[4] = K[3]
	if (not K[2]) then
	else
		r3 = (0.0 - r1)
		r1 = (r3 + D[2][1])
		r3 = A.LocalPosAttr[4]
		r2 = trunc(r3)
		r3 = toint(r2)
		K[5] = (r1 >= r3)
		K[6] = (not K[5])
		if K[5] then
			r2 = W[18][2]
		else
			r2 = 0
		end
		if K[5] then
			r4 = (r2 * 5.0)
			K[4] = f2i(r4)
		end
		if (not K[6]) then
		else
			r4 = (D[8][1] * D[8][1])
			r2 = (D[9][1] * D[9][1])
			r5 = fma(D[8][2], D[8][2], r4)
			r4 = (D[10][1] * D[10][1])
			r6 = fma(D[9][2], D[9][2], r2)
			r2 = fma(D[10][2], D[10][2], r4)
			r4 = A.RandomAttr[1]
			r7 = fma(D[8][3], D[8][3], r5)
			r5 = fma(D[9][3], D[9][3], r6)
			r6 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r5)
			r9 = A.ScaleAttr[1]
			r10 = sqrt(r8)
			r11 = (r6 > 0.0)
			r6 = (r2 > 0.0)
			r2 = (r10 > 0.0)
			r10 = mn(0.0, r4)
			if r11 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r11) then
				r12 = 0
			end
			K[29] = r12
			if r6 then
				r7 = rsq(r5)
				r5 = r7
			else
				r5 = 0
			end
			r7 = r5
			if r2 then
				r5 = rsq(r8)
				r8 = r5
			else
				r8 = 0
			end
			r5 = r8
			r8 = (r10 + (-0.0))
			r10 = clamp(r8, 0.0, 1.0)
			if (not r6) then
				r7 = 0
			end
			K[11] = r7
			if (not r2) then
				r5 = 0
			end
			K[20] = r5
			r8 = (r10 + r9)
			if r11 then
				r10 = (r12 * D[8][1])
				K[31] = r10
			else
				K[31] = 0
			end
			if r11 then
				r10 = (r12 * D[9][1])
				K[26] = r10
			else
				K[26] = 0
			end
			if r6 then
				r10 = (r7 * D[8][2])
				K[25] = r10
			else
				K[25] = 0
			end
			if r6 then
				r10 = (r7 * D[9][2])
				K[23] = r10
			else
				K[23] = 0
			end
			if r2 then
				r10 = (r5 * D[8][3])
				r9 = r10
			else
				r9 = 0
			end
			K[22] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[12] = r9
			else
				K[12] = 0
			end
			if r11 then
				r11 = (r12 * D[10][1])
				K[29] = r11
			end
			if r6 then
				r6 = (r7 * D[10][2])
				K[11] = r6
			end
			if r2 then
				r6 = (r5 * D[10][3])
				K[20] = r6
			end
			if (not r2) then
				K[22] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r6 = A.RandomAttr[3]
			r5 = (r4 + r2)
			r7 = (r2 + r6)
			r11 = (r4 + r6)
			r12 = fma(r5, 0.5, (-0.5))
			r5 = fma(r7, 0.5, (-0.5))
			r7 = fma(r11, 0.5, (-0.5))
			r11 = (r4 * 2.0)
			r9 = floor(r11)
			r11 = (r3 + (-0.070000000298023224))
			r10 = (r9 < 0.0)
			r13 = (r10 and 1.0 or 0.0)
			r10 = (r9 > 0.0)
			r9 = (r10 and 1.0 or 0.0)
			r10 = (r3 + 0)
			r14 = fma(1.1678888240872314, r11, 0.73636001348495483)
			r15 = fma(1.1678888240872314, r11, 0.73636001348495483)
			r16 = fma(1.1678888240872314, r11, 0.73636001348495483)
			r11 = (0.0 - r13)
			r13 = (r11 + r9)
			r11 = (r2 * 2.0)
			r9 = (r6 * 2.0)
			r17 = (r3 + (-0.15999999642372131))
			r18 = floor(r9)
			r9 = fma(r10, 1.9479998437506818, 0.60000002384185791)
			r19 = fma(r10, 1.9479998437506818, 0.60000002384185791)
			r20 = fma(r10, 1.9479998437506818, 0.60000002384185791)
			r10 = floor(r11)
			r11 = (r3 + (-0.27000001072883606))
			r21 = fma(0.66027253407488729, r17, 0.84147000312805176)
			r22 = fma(0.66027253407488729, r17, 0.84147000312805176)
			r23 = fma(0.66027253407488729, r17, 0.84147000312805176)
			r17 = fma(0.24752934345654026, r11, 0.91409999132156372)
			r24 = (r3 + (-0.69999998807907104))
			r25 = fma(0.24752934345654026, r11, 0.91409999132156372)
			r26 = fma(0.24752934345654026, r11, 0.91409999132156372)
			r11 = (r18 < 0.0)
			r27 = (r11 and 1.0 or 0.0)
			r11 = (r3 + (-0.43999999761581421))
			r28 = (r10 < 0.0)
			r29 = (r28 and 1.0 or 0.0)
			r28 = fma(0.078199900062882896, r24, 0.97654002904891968)
			r30 = fma(0.078199900062882896, r24, 0.97654002904891968)
			r31 = fma(0.078199900062882896, r24, 0.97654002904891968)
			r24 = (r18 > 0.0)
			r18 = (r24 and 1.0 or 0.0)
			r24 = (r10 > 0.0)
			r10 = (r24 and 1.0 or 0.0)
			r24 = fma(0.078307897432323512, r11, 0.95617997646331787)
			r32 = (r3 >= 0)
			r33 = (r32 and 1.0 or 0.0)
			r32 = (0.0 - r27)
			r27 = (r32 + r18)
			r32 = (r3 >= 0.070000000298023224)
			r18 = (r32 and 1.0 or 0.0)
			r32 = fma(0.078307897432323512, r11, 0.95617997646331787)
			r34 = (0.0 - r29)
			r29 = (r34 + r10)
			r10 = fma(0.078307897432323512, r11, 0.95617997646331787)
			r11 = fma(r33, (-0.60000002384185791), 0.60000002384185791)
			r34 = fma(r33, (-0.60000002384185791), 0.60000002384185791)
			r35 = (r12 * 0)
			r12 = (r5 * 0)
			r5 = fma(r33, (-0.60000002384185791), 0.60000002384185791)
			r36 = (r7 * 0)
			r7 = (0.0 - r18)
			r37 = fma(r33, r7, r33)
			r33 = (r3 >= 0.15999999642372131)
			r7 = (r33 and 1.0 or 0.0)
			r33 = fma(r35, 2.0, 0)
			r35 = fma(r12, 2.0, 0)
			r12 = fma(r36, 2.0, 0)
			r36 = fma(r9, r37, r11)
			r11 = A.InitRotateAttr[1]
			r9 = A.InitRotateAttr[2]
			r38 = A.InitRotateAttr[3]
			r39 = (0.0 - r7)
			r40 = fma(r18, r39, r18)
			r18 = (r3 >= 0.27000001072883606)
			r39 = (r18 and 1.0 or 0.0)
			r18 = fma(r19, r37, r5)
			r19 = (r29 * 0)
			r29 = fma(r20, r37, r34)
			r34 = A.ScaleAttr[4]
			r20 = (r27 * 0)
			r27 = fma(r14, r40, r36)
			r14 = (0.0 - r39)
			r36 = fma(r7, r14, r7)
			r14 = fma(r15, r40, r18)
			r15 = fma(r16, r40, r29)
			r16 = fma(r21, r36, r27)
			r27 = (r33 * r19)
			r21 = (r35 * r20)
			r40 = (r13 * 1)
			r13 = fma(r22, r36, r14)
			r22 = fma(r23, r36, r15)
			r23 = fma(r27, (-2.0), r33)
			r27 = A.LocalVecAttr[1]
			r33 = A.LocalVecAttr[2]
			r15 = A.LocalVecAttr[3]
			r36 = fma(r21, (-2.0), r35)
			r21 = A.LocalPosAttr[1]
			r35 = A.LocalPosAttr[2]
			r14 = A.LocalPosAttr[3]
			r29 = (r1 + D[2][4])
			r18 = (r3 >= 0.43999999761581421)
			r7 = (r18 and 1.0 or 0.0)
			r18 = (r19 * r11)
			r19 = (r12 * r40)
			r37 = (r20 * r9)
			r20 = (r40 * r38)
			r40 = (r29 * r29)
			r5 = (0.0 - r7)
			r41 = fma(r39, r5, r39)
			r39 = fma(r18, (-2.0), r11)
			r18 = (r3 >= 0.69999998807907104)
			r11 = (r18 and 1.0 or 0.0)
			r18 = fma(r37, (-2.0), r9)
			r37 = fma(r19, (-2.0), r12)
			r19 = (r40 * 0)
			r40 = fma(r25, r41, r13)
			r13 = fma(r17, r41, r16)
			r16 = fma(r26, r41, r22)
			r22 = (0.0 - r11)
			r26 = fma(r7, r22, r7)
			r7 = fma(r20, (-2.0), r38)
			r38 = (r4 + (-0.5))
			r4 = (r6 + (-0.5))
			r6 = (r2 + (-0.5))
			r2 = (r19 * 0.5)
			r20 = (r2 * (-1))
			r2 = (r19 * 0.5)
			r22 = (r2 * 0)
			r2 = (r19 * 0.5)
			r19 = (r2 * 0)
			r2 = (r3 >= 1)
			r3 = (r2 and 1.0 or 0.0)
			r2 = fma(r6, 6.2831854820251465, r18)
			r6 = fma(r24, r26, r13)
			r24 = fma(r4, 0, r7)
			r7 = fma(r38, 0, r39)
			r38 = fma(r32, r26, r40)
			r40 = (0.0 - r3)
			r32 = fma(r11, r40, r11)
			r40 = A.ScaleAttr[2]
			r11 = fma(r29, r33, r20)
			r33 = fma(r36, r1, r2)
			r36 = fma(r37, r1, r24)
			r37 = fma(r23, r1, r7)
			r23 = fma(r10, r26, r16)
			r10 = fma(r28, r32, r6)
			r28 = A.ScaleAttr[3]
			r6 = fma(r30, r32, r38)
			r30 = fma(r29, r27, r19)
			r27 = fma(r11, r34, r35)
			r11 = fma(r31, r32, r23)
			r32 = fma(r3, 1, r10)
			r10 = fma(r3, 1, r6)
			r6 = cos(r37)
			r31 = fma(r30, r34, r21)
			r21 = cos(r36)
			r30 = (r8 * r32)
			r8 = sin(r36)
			r36 = fma(r29, r15, r22)
			r29 = cos(r33)
			r15 = fma(r3, 1, r11)
			r11 = sin(r33)
			r33 = (r31 * D[6][1])
			r3 = (r31 * D[4][1])
			r22 = (r31 * D[5][1])
			K[15] = sin(r37)
			r37 = fma(r36, r34, r14)
			r14 = (r10 * r40)
			K[21] = (r30 * D[3][2])
			r30 = fma(r27, D[6][2], r33)
			K[19] = (r21 * r6)
			r33 = (r15 * r28)
			r15 = fma(r27, D[4][2], r3)
			r3 = (r21 * r29)
			r28 = (r21 * r11)
			r21 = (r8 * r11)
			K[18] = (r6 * r11)
			r11 = (r29 * r8)
			K[27] = (r29 * r6)
			K[32] = (r8 * r6)
			K[7] = (r14 * D[3][3])
			r14 = fma(r27, D[5][2], r22)
			K[28] = fma(K[15], r3, r21)
			K[9] = fma(K[15], r21, r3)
			K[8] = (r33 * D[3][4])
			r33 = (0.0 - r11)
			K[10] = fma(K[15], r28, r33)
			r33 = (0.0 - r28)
			K[14] = fma(K[15], r11, r33)
			r11 = fma(r37, D[4][3], r15)
			r15 = fma(r37, D[5][3], r14)
			K[24] = (r11 + D[4][4])
			K[30] = (r15 + D[5][4])
			r15 = (K[24] * W[10][1])
			r11 = fma(r37, D[6][3], r30)
			r30 = (K[24] * W[11][1])
			r37 = fma(K[30], W[10][2], r15)
			K[17] = (r11 + D[6][4])
			r11 = fma(K[30], W[11][2], r30)
			r30 = fma(K[17], W[10][3], r37)
			r37 = fma(K[17], W[11][3], r11)
			r11 = (r30 + W[10][4])
			r30 = (r37 + W[11][4])
			r37 = fma(0.0, r11, r30)
			r15 = (1.0 / r37)
			r37 = fma(0.0, r30, r11)
			r11 = (r37 * r15)
			r37 = (0.0 - W[18][2])
			r15 = fma(r11, W[18][4], r37)
			r37 = (1.0 / r15)
			r15 = (0.0 - W[18][3])
			r11 = fma(r37, r15, 0)
			r37 = (r11 * 0.066666666666666666)
			r11 = clamp(r37, 0.0, 1.0)
			K[13] = (r11 <= 0.0)
			if (not K[13]) then
			else
				K[16] = (W[18][2] * 5.0)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 1
		r3 = 0
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 1
			r3 = 0
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, (-1), r6)
			r6 = (K[7] * r5)
			r5 = (K[21] * r8)
			r8 = (K[8] * r7)
			r7 = (K[10] * r6)
			r9 = (K[19] * r6)
			r10 = fma(r5, K[9], r7)
			r7 = (K[28] * r6)
			r11 = fma(K[32], r5, r9)
			r9 = (0.0 * r6)
			r6 = fma(K[18], r8, r10)
			r10 = fma(r5, K[14], r7)
			r7 = (0.0 - r8)
			r12 = fma(K[15], r7, r11)
			r7 = fma(0.0, r5, r9)
			r9 = (0.0 + r6)
			r6 = fma(K[27], r8, r10)
			r10 = (0.0 + r12)
			r12 = (r9 * K[31])
			r5 = (r9 * K[26])
			r11 = fma(0.0, r8, r7)
			r7 = (0.0 + r6)
			r6 = fma(r10, K[25], r12)
			r12 = (r9 * K[29])
			r9 = fma(r10, K[23], r5)
			r5 = (r11 + 1.0)
			r11 = fma(r7, K[22], r6)
			r6 = fma(r10, K[11], r12)
			r12 = fma(r7, K[12], r9)
			r9 = fma(K[24], r5, r11)
			r11 = fma(r7, K[20], r6)
			r6 = fma(K[30], r5, r12)
			r12 = (r9 * W[9][1])
			r7 = fma(K[17], r5, r11)
			r11 = (r9 * W[8][1])
			r5 = fma(r6, W[9][2], r12)
			r12 = (r9 * W[10][1])
			r10 = fma(r6, W[8][2], r11)
			r11 = fma(r7, W[9][3], r5)
			r5 = (r9 * W[11][1])
			r9 = fma(r6, W[10][2], r12)
			r12 = fma(r7, W[8][3], r10)
			r10 = (r11 + W[9][4])
			r11 = fma(r6, W[11][2], r5)
			r6 = fma(r7, W[10][3], r9)
			r9 = (r12 + W[8][4])
			r12 = fma(r7, W[11][3], r11)
			r11 = (r6 + W[10][4])
			r6 = (r12 + W[11][4])
			r3 = r9
			r4 = r10
			r1 = r11
			r2 = r6
			if (not K[13]) then
			else
				r1 = K[16]
				r3 = 0
				r4 = 0
			end
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

