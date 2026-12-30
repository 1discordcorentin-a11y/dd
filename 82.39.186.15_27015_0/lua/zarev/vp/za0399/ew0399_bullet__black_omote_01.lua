-- oink.industries
-- lua source: lua/zarev/vp/za0399/ew0399_bullet__black_omote_01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38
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
			r7 = fma(D[9][3], D[9][3], r6)
			r6 = fma(D[8][3], D[8][3], r5)
			r5 = sqrt(r7)
			r8 = fma(D[10][3], D[10][3], r2)
			r2 = sqrt(r6)
			r9 = (r5 > 0.0)
			r5 = sqrt(r8)
			r10 = (r2 > 0.0)
			r2 = A.ScaleAttr[1]
			r11 = mn(0.0, r4)
			if r9 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = (r5 > 0.0)
			r5 = r7
			if r10 then
				r7 = rsq(r6)
				r6 = r7
			else
				r6 = 0
			end
			r7 = r6
			if (not r10) then
				r7 = 0
			end
			K[28] = r7
			r6 = (r11 + (-0.0))
			r11 = clamp(r6, 0.0, 1.0)
			if (not r9) then
				r5 = 0
			end
			K[31] = r5
			if r12 then
				r6 = rsq(r8)
				r8 = r6
			else
				r8 = 0
			end
			r6 = r8
			if r10 then
				r8 = (r7 * D[8][1])
				K[33] = r8
			else
				K[33] = 0
			end
			if r10 then
				r8 = (r7 * D[9][1])
				K[19] = r8
			else
				K[19] = 0
			end
			if r9 then
				r8 = (r5 * D[8][2])
				r13 = r8
			else
				r13 = 0
			end
			K[10] = r13
			if r9 then
				r13 = (r5 * D[9][2])
				r8 = r13
			else
				r8 = 0
			end
			r13 = (r11 + r2)
			K[21] = r8
			if r10 then
				r10 = (r7 * D[10][1])
				K[28] = r10
			end
			if r9 then
				r10 = (r5 * D[10][2])
				K[31] = r10
			end
			if (not r9) then
				K[21] = 0
			end
			if (not r9) then
				K[10] = 0
			end
			if (not r12) then
				r6 = 0
			end
			K[15] = r6
			if r12 then
				r9 = (r6 * D[8][3])
				K[13] = r9
			else
				K[13] = 0
			end
			if r12 then
				r9 = (r6 * D[9][3])
				K[27] = r9
			else
				K[27] = 0
			end
			if r12 then
				r12 = (r6 * D[10][3])
				K[15] = r12
			end
			r12 = (1.0 / r3)
			r3 = (r1 * r12)
			r12 = A.ScaleAttr[4]
			r6 = (r4 * 2.0)
			r9 = floor(r6)
			r6 = A.RandomAttr[2]
			r10 = A.RandomAttr[3]
			r5 = (r9 < 0.0)
			r7 = (r5 and 1.0 or 0.0)
			r5 = (r9 > 0.0)
			r9 = (r5 and 1.0 or 0.0)
			r5 = (r6 * 2.0)
			r8 = floor(r5)
			r5 = (0.0 - r7)
			r7 = (r5 + r9)
			r9 = (r3 + 0)
			r5 = (r3 + (-0.2199999988079071))
			r11 = (r3 + (-0.43000000715255737))
			r2 = (r10 * 2.0)
			r14 = floor(r2)
			r2 = fma(r9, 1.0992273747879124, 0.32975998520851135)
			r15 = fma(r9, 1.0992273747879124, 0.32975998520851135)
			r16 = fma(r9, 1.0992273747879124, 0.32975998520851135)
			r9 = fma(0.70661899619821722, r5, 0.57159000635147095)
			r17 = fma(0.70661899619821722, r5, 0.57159000635147095)
			r18 = fma(0.70661899619821722, r5, 0.57159000635147095)
			r5 = fma(0.48155567250821663, r11, 0.71998000144958496)
			r19 = A.LocalVecAttr[1]
			r20 = A.LocalVecAttr[2]
			r21 = A.LocalVecAttr[3]
			r22 = fma(0.48155567250821663, r11, 0.71998000144958496)
			r23 = A.LocalPosAttr[1]
			r24 = A.LocalPosAttr[2]
			r25 = A.LocalPosAttr[3]
			r26 = (r1 + D[2][4])
			r27 = (r3 + (-0.69999998807907104))
			r28 = fma(0.48155567250821663, r11, 0.71998000144958496)
			r11 = (r8 < 0.0)
			r29 = (r11 and 1.0 or 0.0)
			r11 = (r6 + r10)
			r30 = (r8 > 0.0)
			r8 = (r30 and 1.0 or 0.0)
			r30 = fma(0.18949984751145652, r27, 0.85000002384185791)
			r31 = fma(0.18949984751145652, r27, 0.85000002384185791)
			r32 = (r14 < 0.0)
			r33 = (r32 and 1.0 or 0.0)
			r32 = (r14 > 0.0)
			r14 = (r32 and 1.0 or 0.0)
			r32 = (r4 + r6)
			r34 = (r4 + r10)
			r35 = fma(0.18949984751145652, r27, 0.85000002384185791)
			r27 = (0.0 - r29)
			r29 = (r27 + r8)
			r8 = (0.0 - r33)
			r33 = (r8 + r14)
			r8 = fma(r11, 0.5, (-0.5))
			r11 = fma(r32, 0.5, (-0.5))
			r32 = fma(r34, 0.5, (-0.5))
			r34 = ((-0.043943305035189187) * r26)
			r14 = exp2(r34)
			r34 = fma((-32.830826421560914), r14, 32.830826421560914)
			r14 = (0.0 - r34)
			r34 = (r14 + r26)
			r14 = (r34 * 33.33336512250753)
			r34 = (r14 * 0)
			r14 = (r34 * 0)
			r27 = (r34 * 1)
			r36 = (r34 * 0)
			r34 = ((-0.043943305035189187) * r26)
			r26 = exp2(r34)
			r34 = fma(r26, (-33.33336512250753), 33.33336512250753)
			r26 = fma(r34, r19, r14)
			r19 = (r11 * 0)
			r11 = (r8 * 0)
			r8 = fma(r34, r20, r27)
			r20 = (r32 * 0)
			r32 = fma(r26, r12, r23)
			r23 = fma(r34, r21, r36)
			r21 = fma(r19, 2.0, 0)
			r19 = fma(r11, 2.0, 0)
			r11 = fma(r8, r12, r24)
			r8 = (r32 * D[6][1])
			r24 = (r32 * D[5][1])
			r36 = (r32 * D[4][1])
			r32 = fma(r23, r12, r25)
			r23 = fma(r20, 2.0, 0)
			r20 = fma(r11, D[6][2], r8)
			r8 = fma(r11, D[5][2], r24)
			r24 = fma(r11, D[4][2], r36)
			r36 = (r3 >= 0)
			r11 = (r36 and 1.0 or 0.0)
			r36 = fma(r32, D[6][3], r20)
			r20 = fma(r32, D[4][3], r24)
			r24 = fma(r32, D[5][3], r8)
			r8 = (r1 * (-0.036525840746621956))
			r1 = fma(r11, (-0.32975998520851135), 0.32975998520851135)
			r32 = (r3 >= 0.2199999988079071)
			r12 = (r32 and 1.0 or 0.0)
			r32 = fma(r11, (-0.32975998520851135), 0.32975998520851135)
			K[18] = (r20 + D[4][4])
			K[26] = (r24 + D[5][4])
			K[25] = (r36 + D[6][4])
			r36 = exp2(r8)
			r8 = (0.0 - W[17][1])
			r24 = (K[18] + r8)
			r8 = (0.0 - W[17][2])
			r20 = (K[26] + r8)
			r8 = (r3 >= 0.43000000715255737)
			r25 = (r8 and 1.0 or 0.0)
			r8 = (0.0 - r12)
			r34 = fma(r11, r8, r11)
			r8 = fma(r11, (-0.32975998520851135), 0.32975998520851135)
			r11 = (r29 * 1)
			r29 = (r24 * r24)
			r26 = (0.0 - W[17][3])
			r27 = (K[25] + r26)
			r26 = fma(r2, r34, r1)
			r1 = (0.0 - r25)
			r2 = fma(r12, r1, r12)
			r12 = A.InitRotateAttr[1]
			r1 = A.InitRotateAttr[2]
			r14 = A.InitRotateAttr[3]
			r37 = (r3 >= 0.69999998807907104)
			r38 = (r37 and 1.0 or 0.0)
			r37 = fma(r20, r20, r29)
			r29 = fma(r15, r34, r8)
			r8 = fma(r16, r34, r32)
			r16 = (r21 * r11)
			r34 = (r33 * 1)
			r33 = (0.0 - r38)
			r32 = fma(r25, r33, r25)
			r25 = fma(r27, r27, r37)
			r37 = fma(r17, r2, r29)
			r17 = rsq(r25)
			r25 = fma(r18, r2, r8)
			r18 = (r7 * 1)
			r7 = fma(r16, (-2.0), r21)
			r21 = (r19 * r34)
			r16 = fma(r9, r2, r26)
			r2 = fma(r28, r32, r37)
			r28 = fma(r22, r32, r25)
			r25 = A.ScaleAttr[3]
			r22 = (r23 * r18)
			r37 = (r3 >= 1)
			r3 = (r37 and 1.0 or 0.0)
			r37 = fma(r5, r32, r16)
			r16 = A.ScaleAttr[2]
			r5 = fma(r21, (-2.0), r19)
			r19 = (0.0 - r17)
			K[23] = (r24 * r19)
			r19 = (0.0 - r17)
			K[20] = (r20 * r19)
			r19 = (r11 * r12)
			r11 = fma(r22, (-2.0), r23)
			r23 = (0.0 - r17)
			K[14] = (r27 * r23)
			r23 = (r34 * r1)
			r34 = fma(K[23], 0, r24)
			r24 = fma(K[20], 0, r20)
			r20 = (r18 * r14)
			r18 = fma(r19, (-2.0), r12)
			r19 = (0.0 - r3)
			r12 = fma(r38, r19, r38)
			r38 = fma(K[14], 0, r27)
			r27 = (r34 * r34)
			r34 = fma(r23, (-2.0), r1)
			r1 = fma(r20, (-2.0), r14)
			r20 = (r4 + (-0.5))
			r4 = (r10 + (-0.5))
			r10 = fma(r31, r12, r28)
			r28 = fma(r24, r24, r27)
			r24 = (r6 + (-0.5))
			r6 = fma(r35, r12, r37)
			r37 = fma(r30, r12, r2)
			r2 = fma(r20, 0, r18)
			r18 = fma(r4, 6.2831854820251465, r1)
			r1 = fma(r38, r38, r28)
			r28 = fma(r3, 0.90684998035430908, r10)
			r10 = sqrt(r1)
			r1 = fma(r36, (-40.000038147009036), 40.000038147009036)
			r36 = fma(r24, 6.2831854820251465, r34)
			r34 = fma(r3, 0.90684998035430908, r6)
			r6 = fma(r3, 0.90684998035430908, r37)
			r3 = (r28 * r25)
			r25 = fma(r11, r1, r18)
			r18 = fma(r5, r1, r36)
			r36 = fma(r7, r1, r2)
			r2 = (r13 * r34)
			r34 = (r6 * r16)
			r6 = (r3 * D[3][4])
			r3 = (r17 * r10)
			r17 = (r2 * D[3][2])
			r2 = cos(r25)
			K[29] = sin(r25)
			K[32] = (r6 * r3)
			r6 = cos(r18)
			r25 = sin(r18)
			r18 = (r34 * D[3][3])
			r34 = sin(r36)
			K[8] = (r17 * r3)
			r17 = cos(r36)
			K[12] = (r18 * r3)
			K[17] = (r2 * r6)
			r3 = (r34 * r25)
			r18 = (r17 * r6)
			K[22] = (r2 * r17)
			r36 = (r34 * r6)
			r6 = (r17 * r25)
			r17 = (r2 * r25)
			K[24] = fma(K[29], r18, r3)
			K[30] = (r2 * r34)
			r2 = fma(K[29], r3, r18)
			r18 = (0.0 - r36)
			r3 = fma(K[29], r6, r18)
			K[7] = (0.0 - r17)
			r17 = (0.0 - r6)
			K[9] = fma(K[29], r36, r17)
			K[11] = (0.0 - r3)
			K[16] = (0.0 - r2)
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
			r5 = fma(0.5, (-1), r6)
			r6 = (K[32] * r7)
			r7 = (r8 * K[8])
			r8 = (0.0 - r6)
			r9 = (K[29] * r8)
			r8 = (r5 * K[12])
			r5 = fma(r7, K[17], r9)
			r9 = (r6 * K[22])
			r10 = fma(r8, K[7], r5)
			r5 = fma(r7, K[24], r9)
			r9 = (r6 * K[30])
			r11 = (0.0 * r6)
			r6 = (0.0 + r10)
			r10 = fma(r8, K[11], r5)
			r5 = fma(r7, K[9], r9)
			r9 = fma(0.0, r7, r11)
			r7 = (r6 * K[33])
			r11 = (r6 * K[28])
			r12 = (0.0 + r10)
			r10 = fma(r8, K[16], r5)
			r5 = (0.0 - r8)
			r8 = fma(0.0, r5, r9)
			r9 = (r6 * K[19])
			r6 = fma(r12, K[10], r7)
			r7 = (0.0 + r10)
			r10 = (r8 + 1.0)
			r8 = fma(r12, K[21], r9)
			r9 = fma(r12, K[31], r11)
			r11 = fma(r7, K[13], r6)
			r6 = fma(r7, K[27], r8)
			r8 = fma(r7, K[15], r9)
			r7 = fma(K[18], r10, r11)
			r11 = fma(K[26], r10, r6)
			r6 = fma(K[25], r10, r8)
			r8 = fma(K[23], 0, r7)
			r7 = fma(K[20], 0, r11)
			r11 = fma(K[14], 0, r6)
			r6 = (r8 * W[11][1])
			r10 = (r8 * W[10][1])
			r9 = (r8 * W[9][1])
			r12 = (r8 * W[8][1])
			r8 = fma(r7, W[11][2], r6)
			r6 = fma(r7, W[10][2], r10)
			r10 = fma(r7, W[9][2], r9)
			r9 = fma(r7, W[8][2], r12)
			r12 = fma(r11, W[11][3], r8)
			r8 = fma(r11, W[10][3], r6)
			r6 = fma(r11, W[9][3], r10)
			r10 = fma(r11, W[8][3], r9)
			r9 = (r12 + W[11][4])
			r12 = (r8 + W[10][4])
			r8 = (r6 + W[9][4])
			r6 = (r10 + W[8][4])
			r2 = r6
			r3 = r8
			r1 = r12
			r4 = r9
		end
	end
	return r2, r3, r1, r4
end
return {pre = pre, vert = vert}

