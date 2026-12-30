-- oink.industries
-- lua source: lua/zarev/vp/za0399/ew0399_bullet__black_omote_02_start.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37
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
			r4 = A.ScaleAttr[1]
			r2 = (D[8][1] * D[8][1])
			r5 = (D[9][1] * D[9][1])
			r6 = fma(D[8][2], D[8][2], r2)
			r2 = (D[10][1] * D[10][1])
			r7 = fma(D[9][2], D[9][2], r5)
			r5 = fma(D[8][3], D[8][3], r6)
			r6 = fma(D[10][2], D[10][2], r2)
			r2 = A.RandomAttr[1]
			r8 = sqrt(r5)
			r9 = fma(D[9][3], D[9][3], r7)
			r7 = sqrt(r9)
			r10 = fma(D[10][3], D[10][3], r6)
			r6 = sqrt(r10)
			r11 = (r8 > 0.0)
			r8 = (r7 > 0.0)
			r7 = (r6 > 0.0)
			if r11 then
				r6 = rsq(r5)
				r5 = r6
			else
				r5 = 0
			end
			r6 = mn(0.0, r2)
			r12 = r5
			if r8 then
				r5 = rsq(r9)
				r9 = r5
			else
				r9 = 0
			end
			r5 = r9
			if (not r11) then
				r12 = 0
			end
			K[28] = r12
			if r7 then
				r13 = rsq(r10)
				r10 = r13
			else
				r10 = 0
			end
			r13 = (r6 + (-0.0))
			r6 = clamp(r13, 0.0, 1.0)
			r13 = r10
			if r11 then
				r14 = (r12 * D[8][1])
				r15 = r14
			else
				r15 = 0
			end
			K[24] = r15
			if r11 then
				r15 = (r12 * D[9][1])
				K[31] = r15
			else
				K[31] = 0
			end
			if r8 then
				r15 = (r9 * D[8][2])
				r14 = r15
			else
				r14 = 0
			end
			K[26] = r14
			if r8 then
				r14 = (r9 * D[9][2])
				r15 = r14
			else
				r15 = 0
			end
			K[9] = r15
			if r11 then
				r15 = (r12 * D[10][1])
				K[28] = r15
			end
			r15 = (r6 + r4)
			if r8 then
				r4 = (r9 * D[10][2])
				r5 = r4
			end
			K[29] = r5
			if (not r11) then
				K[24] = 0
			end
			if (not r8) then
				K[29] = 0
			end
			if (not r8) then
				K[9] = 0
			end
			if (not r8) then
				K[26] = 0
			end
			if r7 then
				r8 = (r10 * D[8][3])
				r11 = r8
			else
				r11 = 0
			end
			K[23] = r11
			if r7 then
				r11 = (r10 * D[9][3])
				r8 = r11
			else
				r8 = 0
			end
			K[13] = r8
			if r7 then
				r8 = (r10 * D[10][3])
				r13 = r8
			end
			K[15] = r13
			if (not r7) then
				K[15] = 0
			end
			if (not r7) then
				K[13] = 0
			end
			if (not r7) then
				K[23] = 0
			end
			r7 = (1.0 / r3)
			r3 = (r1 * r7)
			r7 = A.ScaleAttr[4]
			r13 = A.RandomAttr[2]
			r8 = A.RandomAttr[3]
			r10 = (r2 * 2.0)
			r11 = floor(r10)
			r10 = (r11 < 0.0)
			r5 = (r10 and 1.0 or 0.0)
			r10 = (r11 > 0.0)
			r11 = (r10 and 1.0 or 0.0)
			r10 = (r3 + 0)
			r4 = (0.0 - r5)
			r5 = (r4 + r11)
			r11 = (r3 + (-0.2199999988079071))
			r4 = (r3 + (-0.43000000715255737))
			r9 = (r13 * 2.0)
			r6 = floor(r9)
			r9 = (r8 * 2.0)
			r12 = floor(r9)
			r9 = fma(r10, 1.0990454451552598, 0.32980000972747803)
			r14 = fma(r10, 1.0990454451552598, 0.32980000972747803)
			r16 = fma(r10, 1.0990454451552598, 0.32980000972747803)
			r10 = fma(0.70661899619821722, r11, 0.57159000635147095)
			r17 = fma(0.70661899619821722, r11, 0.57159000635147095)
			r18 = fma(0.70661899619821722, r11, 0.57159000635147095)
			r11 = (r3 + (-0.69999998807907104))
			r19 = fma(0.48155567250821663, r4, 0.71998000144958496)
			r20 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r23 = fma(0.48155567250821663, r4, 0.71998000144958496)
			r24 = A.LocalPosAttr[1]
			r25 = A.LocalPosAttr[2]
			r26 = A.LocalPosAttr[3]
			r27 = (r1 + D[2][4])
			r28 = fma(0.48155567250821663, r4, 0.71998000144958496)
			r4 = fma(r11, 0.18949984751145652, 0.85000002384185791)
			r29 = fma(r11, 0.18949984751145652, 0.85000002384185791)
			r30 = fma(r11, 0.18949984751145652, 0.85000002384185791)
			r11 = (r6 < 0.0)
			r31 = (r11 and 1.0 or 0.0)
			r11 = (r6 > 0.0)
			r6 = (r11 and 1.0 or 0.0)
			r11 = (r12 < 0.0)
			r32 = (r11 and 1.0 or 0.0)
			r11 = (r2 + r8)
			r33 = (r12 > 0.0)
			r12 = (r33 and 1.0 or 0.0)
			r33 = (r13 + r8)
			r34 = (r2 + r13)
			r35 = (0.0 - r31)
			r31 = (r35 + r6)
			r6 = (0.0 - r32)
			r32 = (r6 + r12)
			r6 = fma(r33, 0.5, (-0.5))
			r33 = fma(r11, 0.5, (-0.5))
			r11 = fma(r34, 0.5, (-0.5))
			r34 = ((-0.043943305035189187) * r27)
			r12 = exp2(r34)
			r34 = fma((-32.830826421560914), r12, 32.830826421560914)
			r12 = (0.0 - r34)
			r34 = (r12 + r27)
			r12 = (r34 * 33.33336512250753)
			r34 = (r12 * 0)
			r12 = (r34 * 0)
			r35 = (r34 * 1)
			r36 = (r34 * 0)
			r34 = ((-0.043943305035189187) * r27)
			r27 = exp2(r34)
			r34 = fma(r27, (-33.33336512250753), 33.33336512250753)
			r27 = fma(r34, r20, r12)
			r12 = (r11 * 0)
			r11 = (r6 * 0)
			r6 = fma(r34, r21, r35)
			r21 = (r33 * 0)
			r33 = fma(r27, r7, r24)
			r24 = fma(r34, r22, r36)
			r36 = fma(r12, 2.0, 0)
			r12 = fma(r11, 2.0, 0)
			r11 = fma(r6, r7, r25)
			r6 = (r33 * D[6][1])
			r25 = (r33 * D[5][1])
			r34 = (r33 * D[4][1])
			r33 = fma(r24, r7, r26)
			r24 = fma(r21, 2.0, 0)
			r21 = fma(r11, D[6][2], r6)
			r6 = fma(r11, D[5][2], r25)
			r25 = fma(r11, D[4][2], r34)
			r34 = (r3 >= 0)
			r11 = (r34 and 1.0 or 0.0)
			r34 = fma(r33, D[6][3], r21)
			r21 = fma(r33, D[4][3], r25)
			r25 = fma(r33, D[5][3], r6)
			r33 = (r1 * (-0.036525840746621956))
			r1 = fma(r11, (-0.32980000972747803), 0.32980000972747803)
			r6 = (r3 >= 0.2199999988079071)
			r7 = (r6 and 1.0 or 0.0)
			r6 = fma(r11, (-0.32980000972747803), 0.32980000972747803)
			K[21] = (r21 + D[4][4])
			K[16] = (r25 + D[5][4])
			K[17] = (r34 + D[6][4])
			r34 = exp2(r33)
			r33 = (0.0 - W[17][1])
			r25 = (K[21] + r33)
			r33 = (0.0 - W[17][2])
			r21 = (K[16] + r33)
			r33 = (r3 >= 0.43000000715255737)
			r26 = (r33 and 1.0 or 0.0)
			r33 = (0.0 - r7)
			r22 = fma(r11, r33, r11)
			r33 = fma(r11, (-0.32980000972747803), 0.32980000972747803)
			r11 = (r31 * 1)
			r31 = (r25 * r25)
			r27 = (0.0 - W[17][3])
			r35 = (K[17] + r27)
			r27 = fma(r9, r22, r1)
			r1 = (0.0 - r26)
			r9 = fma(r7, r1, r7)
			r7 = A.InitRotateAttr[1]
			r1 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			r37 = fma(r16, r22, r6)
			r16 = fma(r21, r21, r31)
			r31 = (r3 >= 0.69999998807907104)
			r6 = (r31 and 1.0 or 0.0)
			r31 = fma(r14, r22, r33)
			r22 = (r36 * r11)
			r33 = (r32 * 1)
			r32 = fma(r18, r9, r37)
			r18 = fma(r35, r35, r16)
			r16 = (0.0 - r6)
			r37 = fma(r26, r16, r26)
			r26 = rsq(r18)
			r18 = fma(r17, r9, r31)
			r17 = (r5 * 1)
			r5 = fma(r22, (-2.0), r36)
			r36 = (r3 >= 1)
			r3 = (r36 and 1.0 or 0.0)
			r36 = (r12 * r33)
			r22 = fma(r23, r37, r32)
			r23 = A.ScaleAttr[3]
			r32 = fma(r28, r37, r18)
			r18 = (r24 * r17)
			r28 = fma(r10, r9, r27)
			r9 = fma(r36, (-2.0), r12)
			r36 = (r13 + (-0.5))
			r13 = (0.0 - r26)
			K[22] = (r25 * r13)
			r13 = (0.0 - r26)
			K[18] = (r21 * r13)
			r13 = (r11 * r7)
			r11 = (r33 * r1)
			r33 = fma(r18, (-2.0), r24)
			r18 = (r17 * r20)
			r17 = fma(K[22], 0, r25)
			r25 = fma(K[18], 0, r21)
			r21 = (0.0 - r26)
			K[25] = (r35 * r21)
			r21 = fma(r13, (-2.0), r7)
			r13 = (0.0 - r3)
			r7 = fma(r6, r13, r6)
			r13 = fma(r11, (-2.0), r1)
			r1 = (r17 * r17)
			r17 = fma(r18, (-2.0), r20)
			r20 = fma(r19, r37, r28)
			r37 = A.ScaleAttr[2]
			r19 = (r2 + (-0.5))
			r2 = (r8 + (-0.5))
			r8 = fma(K[25], 0, r35)
			r35 = fma(r25, r25, r1)
			r1 = fma(r30, r7, r22)
			r30 = fma(r29, r7, r20)
			r20 = fma(r4, r7, r32)
			r7 = fma(r19, 0, r21)
			r21 = fma(r2, 6.2831854820251465, r17)
			r17 = fma(r8, r8, r35)
			r35 = fma(r3, 0.90684998035430908, r1)
			r1 = sqrt(r17)
			r17 = fma(r34, (-40.000038147009036), 40.000038147009036)
			r34 = fma(r36, 6.2831854820251465, r13)
			r36 = fma(r3, 0.90684998035430908, r30)
			r30 = fma(r3, 0.90684998035430908, r20)
			r3 = (r35 * r23)
			r23 = fma(r33, r17, r21)
			r33 = fma(r9, r17, r34)
			r9 = fma(r5, r17, r7)
			r17 = (r15 * r36)
			r36 = (r3 * D[3][4])
			r3 = (r26 * r1)
			r26 = (r30 * r37)
			r37 = (r17 * D[3][2])
			r17 = cos(r23)
			K[32] = sin(r23)
			K[7] = (r36 * r3)
			r36 = sin(r33)
			r23 = cos(r33)
			r33 = sin(r9)
			K[10] = (r37 * r3)
			r37 = cos(r9)
			r9 = (r26 * D[3][3])
			K[11] = (r9 * r3)
			K[14] = (r17 * r23)
			r3 = (r33 * r36)
			r9 = (r37 * r23)
			K[19] = (r17 * r37)
			r26 = (r33 * r23)
			r23 = (r37 * r36)
			K[20] = fma(K[32], r9, r3)
			r37 = (r17 * r36)
			K[30] = (r17 * r33)
			r17 = fma(K[32], r3, r9)
			r9 = (0.0 - r26)
			r3 = fma(K[32], r23, r9)
			r9 = (0.0 - r23)
			K[27] = fma(K[32], r26, r9)
			K[33] = (0.0 - r37)
			K[8] = (0.0 - r3)
			K[12] = (0.0 - r17)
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
			r5 = (K[7] * r7)
			r7 = fma(0.5, (-1), r6)
			r6 = (K[10] * r8)
			r8 = (0.0 - r5)
			r9 = (K[32] * r8)
			r8 = (K[11] * r7)
			r7 = fma(r6, K[14], r9)
			r9 = (r5 * K[19])
			r10 = fma(r6, K[20], r9)
			r9 = fma(r8, K[33], r7)
			r7 = (r5 * K[30])
			r11 = (0.0 * r5)
			r5 = fma(r8, K[8], r10)
			r10 = (0.0 + r9)
			r9 = fma(r6, K[27], r7)
			r7 = fma(0.0, r6, r11)
			r11 = (0.0 + r5)
			r5 = (r10 * K[24])
			r6 = fma(r8, K[12], r9)
			r9 = (r10 * K[31])
			r12 = (0.0 - r8)
			r8 = fma(0.0, r12, r7)
			r12 = (r10 * K[28])
			r10 = fma(r11, K[26], r5)
			r5 = (0.0 + r6)
			r6 = fma(r11, K[9], r9)
			r9 = (r8 + 1.0)
			r8 = fma(r11, K[29], r12)
			r12 = fma(r5, K[23], r10)
			r10 = fma(r5, K[13], r6)
			r6 = fma(r5, K[15], r8)
			r8 = fma(K[21], r9, r12)
			r12 = fma(K[16], r9, r10)
			r10 = fma(K[17], r9, r6)
			r6 = fma(K[22], 0, r8)
			r8 = fma(K[18], 0, r12)
			r12 = fma(K[25], 0, r10)
			r10 = (r6 * W[11][1])
			r9 = (r6 * W[10][1])
			r5 = (r6 * W[9][1])
			r11 = (r6 * W[8][1])
			r6 = fma(r8, W[11][2], r10)
			r10 = fma(r8, W[10][2], r9)
			r9 = fma(r8, W[9][2], r5)
			r5 = fma(r8, W[8][2], r11)
			r8 = fma(r12, W[11][3], r6)
			r6 = fma(r12, W[10][3], r10)
			r10 = fma(r12, W[9][3], r9)
			r9 = fma(r12, W[8][3], r5)
			r12 = (r8 + W[11][4])
			r8 = (r6 + W[10][4])
			r6 = (r10 + W[9][4])
			r10 = (r9 + W[8][4])
			r2 = r10
			r3 = r6
			r1 = r8
			r4 = r12
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

