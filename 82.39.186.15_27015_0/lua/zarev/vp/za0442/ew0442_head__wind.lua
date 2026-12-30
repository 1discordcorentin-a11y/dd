-- oink.industries
-- lua source: lua/zarev/vp/za0442/ew0442_head__wind.lua
local H = ...
local clamp = H.clamp
local cos = H.cos
local exp2 = H.exp2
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31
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
			r4 = A.RandomAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[10][2], D[10][2], r2)
			r2 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r5)
			r8 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r2)
			r9 = (r7 > 0.0)
			r7 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = mn(0.0, r4)
			r12 = r7
			r13 = r6
			if r9 then
				r14 = rsq(r5)
				r5 = r14
			else
				r5 = 0
			end
			r14 = (r7 > 0.0)
			r7 = r5
			if r10 then
				r5 = rsq(r2)
				r2 = r5
			else
				r2 = 0
			end
			r5 = (r11 + (-0.0))
			r11 = clamp(r5, 0.0, 1.0)
			r5 = r2
			if (not r9) then
				r7 = 0
			end
			K[25] = r7
			if (not r9) then
				r12 = 0
			end
			K[17] = r12
			if (not r10) then
				r5 = 0
			end
			K[22] = r5
			if r14 then
				r12 = rsq(r8)
				r8 = r12
			else
				r8 = 0
			end
			r12 = (r11 + r6)
			r11 = r8
			if r9 then
				r8 = (r7 * D[8][1])
				K[17] = r8
			end
			if r9 then
				r8 = (r7 * D[9][1])
				r13 = r8
			end
			K[27] = r13
			if r10 then
				r13 = (r5 * D[8][2])
				r8 = r13
			else
				r8 = 0
			end
			K[14] = r8
			if r10 then
				r8 = (r5 * D[9][2])
				K[24] = r8
			else
				K[24] = 0
			end
			if r9 then
				r8 = (r7 * D[10][1])
				K[25] = r8
			end
			if r10 then
				r8 = (r5 * D[10][2])
				K[22] = r8
			end
			if (not r9) then
				K[27] = 0
			end
			if (not r10) then
				K[14] = 0
			end
			if (not r14) then
				r11 = 0
			end
			K[23] = r11
			if r14 then
				r10 = (r11 * D[8][3])
				K[12] = r10
			else
				K[12] = 0
			end
			if r14 then
				r10 = (r11 * D[9][3])
				K[7] = r10
			else
				K[7] = 0
			end
			if r14 then
				r14 = (r11 * D[10][3])
				K[23] = r14
			end
			r14 = (1.0 / r3)
			r3 = (r1 * r14)
			r14 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r10 = (r4 + r14)
			r9 = (r14 + r11)
			r8 = (r4 + r11)
			r5 = fma(r10, 0.5, (-0.5))
			r10 = fma(r9, 0.5, (-0.5))
			r9 = fma(r8, 0.5, (-0.5))
			r8 = (r4 * 2.0)
			r7 = floor(r8)
			r8 = (r11 * 2.0)
			r13 = floor(r8)
			r8 = (r14 * 2.0)
			r6 = floor(r8)
			r8 = (r7 < 0.0)
			r2 = (r8 and 1.0 or 0.0)
			r8 = (r5 * 0)
			r5 = (r7 > 0.0)
			r7 = (r5 and 1.0 or 0.0)
			r5 = (r3 + 0)
			r15 = (r9 * 0)
			r9 = (r3 + (-0.15999999642372131))
			r16 = fma(r5, 2.6249997904524163, 1)
			r17 = (r13 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(r5, 3.2197500367406766, 0.33939000964164734)
			r19 = fma(1.6190477136581627, r9, 1.4199999570846558)
			r20 = fma(1.3275236782989857, r9, 0.85455000400543213)
			r21 = fma(1.6190477136581627, r9, 1.4199999570846558)
			r9 = fma(r5, 2.6249997904524163, 1)
			r5 = (r13 > 0.0)
			r13 = (r5 and 1.0 or 0.0)
			r5 = (r3 + (-0.37000000476837158))
			r22 = (r6 < 0.0)
			r23 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r2)
			r2 = (r22 + r7)
			r22 = (r6 > 0.0)
			r6 = (r22 and 1.0 or 0.0)
			r22 = (0.0 - r18)
			r18 = (r22 + r13)
			r22 = (r3 >= 0)
			r13 = (r22 and 1.0 or 0.0)
			r22 = fma(r5, 0.38095239897343774, 1.7599999904632568)
			r7 = fma(r5, 0.18519049739224946, 1.1333299875259399)
			r24 = fma(r5, 0.38095239897343774, 1.7599999904632568)
			r5 = (0.0 - r23)
			r23 = (r5 + r6)
			r6 = fma(r13, (-0.33939000964164734), 0.33939000964164734)
			r5 = (r3 >= 0.15999999642372131)
			r25 = (r5 and 1.0 or 0.0)
			r5 = (r10 * 0)
			r10 = fma(r13, (-1), 1)
			r26 = fma(r13, (-1), 1)
			r27 = (0.0 - r25)
			r28 = fma(r13, r27, r13)
			r13 = (r2 * 0)
			r2 = fma(r8, 2.0, 0)
			r8 = fma(r5, 2.0, 0)
			r5 = fma(r15, 2.0, 0)
			r15 = (r3 >= 0.37000000476837158)
			r27 = (r15 and 1.0 or 0.0)
			r15 = fma(r16, r28, r10)
			r10 = fma(r17, r28, r6)
			r6 = fma(r9, r28, r26)
			r28 = A.InitRotateAttr[1]
			r9 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r17 = (0.0 - r27)
			r16 = fma(r25, r17, r25)
			r17 = (r23 * 0)
			r23 = A.ScaleAttr[4]
			r25 = (r3 >= 1)
			r3 = (r25 and 1.0 or 0.0)
			r25 = (r18 * 0)
			r18 = A.ScaleAttr[2]
			r29 = fma(r19, r16, r15)
			r19 = fma(r20, r16, r10)
			r10 = A.ScaleAttr[3]
			r20 = fma(r21, r16, r6)
			r16 = (0.0 - r3)
			r6 = fma(r27, r16, r27)
			r16 = (r2 * r17)
			r27 = (r5 * r13)
			r21 = fma(r22, r6, r29)
			r22 = fma(r7, r6, r19)
			r19 = fma(r24, r6, r20)
			r20 = A.LocalVecAttr[1]
			r24 = A.LocalVecAttr[2]
			r6 = A.LocalVecAttr[3]
			r7 = fma(r16, (-2.0), r2)
			r16 = A.LocalPosAttr[1]
			r2 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r15 = (r1 + D[2][4])
			r30 = (r13 * r26)
			r13 = (r8 * r25)
			r31 = (r17 * r28)
			r17 = (r25 * r9)
			r25 = fma(r27, (-2.0), r5)
			r5 = fma(r30, (-2.0), r26)
			r26 = fma(r13, (-2.0), r8)
			r8 = fma(r31, (-2.0), r28)
			r28 = fma(r17, (-2.0), r9)
			r9 = fma(r3, 1.25, r22)
			r22 = fma(r3, 2, r21)
			r21 = fma(r3, 2, r19)
			r19 = (r4 + (-0.5))
			r4 = (r14 + (-0.5))
			r14 = (r11 + (-0.5))
			r11 = ((-0.15200313166341733) * r15)
			r3 = exp2(r11)
			r11 = fma((-9.4912190572137671), r3, 9.4912190572137671)
			r3 = (0.0 - r11)
			r11 = (r3 + r15)
			r3 = (r11 * 9.9999976158147774)
			r11 = (r3 * 0)
			r3 = (r11 * 0)
			r17 = (r11 * (-1))
			r31 = (r11 * 0)
			r11 = ((-0.15200313166341733) * r15)
			r15 = exp2(r11)
			r11 = fma(r15, (-9.9999976158147774), 9.9999976158147774)
			r15 = fma(r4, 6.2831854820251465, r28)
			r28 = fma(r19, 0, r8)
			r19 = fma(r14, 0, r5)
			r5 = (r12 * r22)
			r22 = fma(r11, r20, r3)
			r3 = fma(r11, r24, r17)
			r17 = fma(r26, r1, r15)
			r26 = fma(r7, r1, r28)
			r28 = fma(r25, r1, r19)
			r25 = fma(r11, r6, r31)
			r6 = (r9 * r18)
			K[30] = (r5 * D[3][2])
			r5 = fma(r22, r23, r16)
			r22 = fma(r3, r23, r2)
			r3 = cos(r26)
			r2 = sin(r26)
			r26 = fma(r25, r23, r29)
			r23 = cos(r28)
			r29 = sin(r28)
			r28 = (r21 * r10)
			r21 = sin(r17)
			K[13] = (r6 * D[3][3])
			r6 = cos(r17)
			r17 = (r5 * D[6][1])
			r10 = (r5 * D[4][1])
			r25 = (r5 * D[5][1])
			K[16] = (r28 * D[3][4])
			r28 = fma(r22, D[6][2], r17)
			K[15] = (r23 * r2)
			K[21] = (r23 * r3)
			r17 = fma(r22, D[4][2], r10)
			r10 = (r3 * r21)
			r5 = (r2 * r6)
			r16 = (r3 * r6)
			r3 = (r2 * r21)
			K[20] = (r23 * r6)
			K[29] = (0.0 - r29)
			r6 = fma(r22, D[5][2], r25)
			K[8] = (r23 * r21)
			r23 = (0.0 - r10)
			K[26] = fma(r29, r5, r23)
			r23 = (0.0 - r5)
			K[28] = fma(r29, r10, r23)
			K[11] = fma(r29, r16, r3)
			K[9] = fma(r29, r3, r16)
			r29 = fma(r26, D[6][3], r28)
			r28 = fma(r26, D[4][3], r17)
			r17 = fma(r26, D[5][3], r6)
			K[10] = (r28 + D[4][4])
			K[19] = (r17 + D[5][4])
			K[18] = (r29 + D[6][4])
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
		r2 = 0
		r3 = 0
		r4 = 1
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 0
			r4 = 1
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = fma(0.5, 0, r6)
			r6 = (K[30] * r8)
			r8 = (K[13] * r5)
			r5 = (K[16] * r7)
			r7 = (r8 * K[29])
			r9 = (r8 * K[21])
			r10 = fma(r6, K[20], r7)
			r7 = (r8 * K[15])
			r11 = fma(r6, K[11], r9)
			r9 = fma(K[8], r5, r10)
			r10 = (0.0 * r8)
			r8 = fma(r6, K[26], r7)
			r7 = fma(K[28], r5, r11)
			r11 = (0.0 + r9)
			r9 = fma(0.0, r6, r10)
			r10 = fma(K[9], r5, r8)
			r8 = (0.0 + r7)
			r7 = (r11 * K[17])
			r6 = (r11 * K[27])
			r12 = fma(0.0, r5, r9)
			r5 = (0.0 + r10)
			r10 = fma(r8, K[14], r7)
			r7 = (r11 * K[25])
			r11 = fma(r8, K[24], r6)
			r6 = (r12 + 1.0)
			r12 = fma(r5, K[12], r10)
			r10 = fma(r8, K[22], r7)
			r7 = fma(r5, K[7], r11)
			r11 = fma(K[10], r6, r12)
			r12 = fma(r5, K[23], r10)
			r5 = fma(K[19], r6, r7)
			r7 = (r11 * W[9][1])
			r10 = (r11 * W[8][1])
			r8 = fma(K[18], r6, r12)
			r12 = fma(r5, W[9][2], r7)
			r7 = (r11 * W[10][1])
			r6 = fma(r5, W[8][2], r10)
			r10 = fma(r8, W[9][3], r12)
			r12 = (r11 * W[11][1])
			r11 = fma(r5, W[10][2], r7)
			r7 = fma(r8, W[8][3], r6)
			r6 = (r10 + W[9][4])
			r10 = fma(r5, W[11][2], r12)
			r5 = fma(r8, W[10][3], r11)
			r11 = (r7 + W[8][4])
			r7 = fma(r8, W[11][3], r10)
			r8 = (r5 + W[10][4])
			r5 = (r7 + W[11][4])
			r2 = r11
			r3 = r6
			r1 = r8
			r4 = r5
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

