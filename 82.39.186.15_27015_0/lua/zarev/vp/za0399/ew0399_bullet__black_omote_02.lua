-- oink.industries
-- lua source: lua/zarev/vp/za0399/ew0399_bullet__black_omote_02.lua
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
			K[29] = r5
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
				K[20] = r8
			else
				K[20] = 0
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
				K[29] = r10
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
			K[16] = r6
			if r12 then
				r9 = (r6 * D[8][3])
				K[14] = r9
			else
				K[14] = 0
			end
			if r12 then
				r9 = (r6 * D[9][3])
				K[7] = r9
			else
				K[7] = 0
			end
			if r12 then
				r12 = (r6 * D[10][3])
				K[16] = r12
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
			r5 = (0.0 - r7)
			r7 = (r5 + r9)
			r9 = (r3 + 0)
			r5 = (r3 + (-0.2199999988079071))
			r8 = (r3 + (-0.43000000715255737))
			r11 = (r6 * 2.0)
			r2 = (r10 * 2.0)
			r14 = floor(r11)
			r11 = floor(r2)
			r2 = fma(r9, 1.0992273747879124, 0.32975998520851135)
			r15 = fma(r9, 1.0992273747879124, 0.32975998520851135)
			r16 = fma(r9, 1.0992273747879124, 0.32975998520851135)
			r9 = fma(0.70661899619821722, r5, 0.57159000635147095)
			r17 = fma(0.70661899619821722, r5, 0.57159000635147095)
			r18 = fma(0.70661899619821722, r5, 0.57159000635147095)
			r5 = (r3 + (-0.69999998807907104))
			r19 = fma(0.48155567250821663, r8, 0.71998000144958496)
			r20 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r22 = A.LocalVecAttr[3]
			r23 = fma(0.48155567250821663, r8, 0.71998000144958496)
			r24 = A.LocalPosAttr[1]
			r25 = A.LocalPosAttr[2]
			r26 = A.LocalPosAttr[3]
			r27 = (r1 + D[2][4])
			r28 = fma(0.48155567250821663, r8, 0.71998000144958496)
			r8 = fma(r5, 0.18949984751145652, 0.85000002384185791)
			r29 = fma(r5, 0.18949984751145652, 0.85000002384185791)
			r30 = fma(r5, 0.18949984751145652, 0.85000002384185791)
			r5 = (r14 < 0.0)
			r31 = (r5 and 1.0 or 0.0)
			r5 = (r14 > 0.0)
			r14 = (r5 and 1.0 or 0.0)
			r5 = (r11 < 0.0)
			r32 = (r5 and 1.0 or 0.0)
			r5 = (r4 + r10)
			r33 = (r11 > 0.0)
			r11 = (r33 and 1.0 or 0.0)
			r33 = (r6 + r10)
			r34 = (r4 + r6)
			r35 = (0.0 - r31)
			r31 = (r35 + r14)
			r14 = (0.0 - r32)
			r32 = (r14 + r11)
			r14 = fma(r33, 0.5, (-0.5))
			r33 = fma(r5, 0.5, (-0.5))
			r5 = fma(r34, 0.5, (-0.5))
			r34 = ((-0.043943305035189187) * r27)
			r11 = exp2(r34)
			r34 = fma((-32.830826421560914), r11, 32.830826421560914)
			r11 = (0.0 - r34)
			r34 = (r11 + r27)
			r11 = (r34 * 33.33336512250753)
			r34 = (r11 * 0)
			r11 = (r34 * 0)
			r35 = (r34 * 1)
			r36 = (r34 * 0)
			r34 = ((-0.043943305035189187) * r27)
			r27 = exp2(r34)
			r34 = fma(r27, (-33.33336512250753), 33.33336512250753)
			r27 = fma(r34, r20, r11)
			r11 = (r5 * 0)
			r5 = (r14 * 0)
			r14 = fma(r34, r21, r35)
			r21 = (r33 * 0)
			r33 = fma(r27, r12, r24)
			r24 = fma(r34, r22, r36)
			r22 = fma(r11, 2.0, 0)
			r11 = fma(r5, 2.0, 0)
			r5 = fma(r14, r12, r25)
			r14 = (r33 * D[6][1])
			r25 = (r33 * D[5][1])
			r36 = (r33 * D[4][1])
			r33 = fma(r24, r12, r26)
			r24 = fma(r21, 2.0, 0)
			r21 = fma(r5, D[6][2], r14)
			r14 = fma(r5, D[5][2], r25)
			r25 = fma(r5, D[4][2], r36)
			r5 = (r3 >= 0)
			r36 = (r5 and 1.0 or 0.0)
			r5 = fma(r33, D[6][3], r21)
			r21 = fma(r33, D[4][3], r25)
			r25 = fma(r33, D[5][3], r14)
			r33 = (r1 * (-0.036525840746621956))
			r1 = fma(r36, (-0.32975998520851135), 0.32975998520851135)
			r14 = (r3 >= 0.2199999988079071)
			r12 = (r14 and 1.0 or 0.0)
			r14 = fma(r36, (-0.32975998520851135), 0.32975998520851135)
			K[22] = (r21 + D[4][4])
			K[24] = (r25 + D[5][4])
			K[17] = (r5 + D[6][4])
			r5 = exp2(r33)
			r33 = (0.0 - W[17][1])
			r25 = (K[22] + r33)
			r33 = (0.0 - W[17][2])
			r21 = (K[24] + r33)
			r33 = (r3 >= 0.43000000715255737)
			r26 = (r33 and 1.0 or 0.0)
			r33 = (0.0 - r12)
			r34 = fma(r36, r33, r36)
			r33 = fma(r36, (-0.32975998520851135), 0.32975998520851135)
			r36 = (r31 * 1)
			r31 = (r25 * r25)
			r27 = (0.0 - W[17][3])
			r35 = (K[17] + r27)
			r27 = fma(r2, r34, r1)
			r1 = (0.0 - r26)
			r2 = fma(r12, r1, r12)
			r12 = A.InitRotateAttr[1]
			r1 = A.InitRotateAttr[2]
			r20 = A.InitRotateAttr[3]
			r37 = fma(r16, r34, r14)
			r16 = fma(r21, r21, r31)
			r31 = (r3 >= 0.69999998807907104)
			r14 = (r31 and 1.0 or 0.0)
			r31 = fma(r15, r34, r33)
			r34 = (r22 * r36)
			r33 = (r32 * 1)
			r32 = fma(r18, r2, r37)
			r18 = fma(r35, r35, r16)
			r16 = (0.0 - r14)
			r37 = fma(r26, r16, r26)
			r26 = rsq(r18)
			r18 = fma(r17, r2, r31)
			r17 = (r7 * 1)
			r7 = fma(r34, (-2.0), r22)
			r22 = (r3 >= 1)
			r3 = (r22 and 1.0 or 0.0)
			r22 = (r11 * r33)
			r34 = fma(r23, r37, r32)
			r32 = A.ScaleAttr[3]
			r23 = fma(r28, r37, r18)
			r28 = (r24 * r17)
			r18 = fma(r9, r2, r27)
			r2 = fma(r22, (-2.0), r11)
			r22 = (r6 + (-0.5))
			r6 = (0.0 - r26)
			K[23] = (r25 * r6)
			r6 = (0.0 - r26)
			K[18] = (r21 * r6)
			r6 = (r36 * r12)
			r36 = (r33 * r1)
			r33 = fma(r28, (-2.0), r24)
			r28 = (r17 * r20)
			r17 = fma(K[23], 0, r25)
			r25 = fma(K[18], 0, r21)
			r21 = (0.0 - r26)
			K[25] = (r35 * r21)
			r21 = fma(r6, (-2.0), r12)
			r6 = (0.0 - r3)
			r12 = fma(r14, r6, r14)
			r6 = fma(r36, (-2.0), r1)
			r36 = (r17 * r17)
			r17 = fma(r28, (-2.0), r20)
			r20 = fma(r19, r37, r18)
			r18 = A.ScaleAttr[2]
			r37 = (r4 + (-0.5))
			r4 = (r10 + (-0.5))
			r10 = fma(K[25], 0, r35)
			r35 = fma(r25, r25, r36)
			r36 = fma(r30, r12, r34)
			r34 = fma(r29, r12, r20)
			r20 = fma(r8, r12, r23)
			r12 = fma(r37, 0, r21)
			r21 = fma(r4, 6.2831854820251465, r17)
			r17 = fma(r10, r10, r35)
			r35 = fma(r3, 0.90684998035430908, r36)
			r36 = sqrt(r17)
			r17 = fma(r5, (-40.000038147009036), 40.000038147009036)
			r5 = fma(r22, 6.2831854820251465, r6)
			r22 = fma(r3, 0.90684998035430908, r34)
			r34 = fma(r3, 0.90684998035430908, r20)
			r3 = (r35 * r32)
			r32 = fma(r33, r17, r21)
			r33 = fma(r2, r17, r5)
			r2 = fma(r7, r17, r12)
			r7 = (r13 * r22)
			r13 = (r3 * D[3][4])
			r3 = (r26 * r36)
			r26 = (r34 * r18)
			r18 = (r7 * D[3][2])
			r7 = cos(r32)
			K[32] = sin(r32)
			K[8] = (r13 * r3)
			r13 = sin(r33)
			r32 = cos(r33)
			r33 = sin(r2)
			K[11] = (r18 * r3)
			r18 = cos(r2)
			r2 = (r26 * D[3][3])
			K[12] = (r2 * r3)
			K[15] = (r7 * r32)
			r2 = (r33 * r13)
			r3 = (r18 * r32)
			K[19] = (r7 * r18)
			r26 = (r33 * r32)
			r32 = (r18 * r13)
			K[31] = fma(K[32], r3, r2)
			r18 = (r7 * r13)
			K[26] = (r7 * r33)
			r33 = fma(K[32], r2, r3)
			r3 = (0.0 - r26)
			r2 = fma(K[32], r32, r3)
			r3 = (0.0 - r32)
			K[27] = fma(K[32], r26, r3)
			K[30] = (0.0 - r18)
			K[9] = (0.0 - r2)
			K[13] = (0.0 - r33)
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11
	if K[1] then
		r1 = i2f(K[3])
	else
		r1 = 0
	end
	if (not K[2]) then
		r2 = 0
		r3 = 1
		r4 = 0
	else
		if K[5] then
			r1 = i2f(K[4])
		end
		if (not K[6]) then
			r2 = 0
			r3 = 1
			r4 = 0
		else
			r5 = px
			r6 = py
			r7 = pz
			r8 = fma(0.5, 0, r5)
			r5 = (K[8] * r7)
			r7 = fma(0.5, (-1), r6)
			r6 = (K[11] * r8)
			r8 = (0.0 - r5)
			r9 = (K[32] * r8)
			r8 = (K[12] * r7)
			r7 = fma(r6, K[15], r9)
			r9 = (r5 * K[19])
			r10 = fma(r6, K[31], r9)
			r9 = fma(r8, K[30], r7)
			r7 = (r5 * K[26])
			r11 = (0.0 * r5)
			r5 = fma(r8, K[9], r10)
			r10 = (0.0 + r9)
			r9 = fma(r6, K[27], r7)
			r7 = fma(0.0, r6, r11)
			r11 = (0.0 + r5)
			r5 = (r10 * K[33])
			r6 = fma(r8, K[13], r9)
			r9 = (0.0 - r8)
			r8 = fma(0.0, r9, r7)
			r7 = fma(r11, K[10], r5)
			r5 = (r10 * K[20])
			r9 = (0.0 + r6)
			r6 = (r10 * K[28])
			r10 = (r8 + 1.0)
			r8 = fma(r11, K[21], r5)
			r5 = fma(r9, K[14], r7)
			r7 = fma(r11, K[29], r6)
			r11 = fma(r9, K[7], r8)
			r8 = fma(K[22], r10, r5)
			r5 = fma(r9, K[16], r7)
			r7 = fma(K[24], r10, r11)
			r11 = fma(K[23], 0, r8)
			r8 = fma(K[17], r10, r5)
			r10 = fma(K[18], 0, r7)
			r7 = (r11 * W[11][1])
			r5 = (r11 * W[10][1])
			r9 = (r11 * W[9][1])
			r6 = (r11 * W[8][1])
			r11 = fma(K[25], 0, r8)
			r8 = fma(r10, W[11][2], r7)
			r7 = fma(r10, W[10][2], r5)
			r5 = fma(r10, W[9][2], r9)
			r9 = fma(r10, W[8][2], r6)
			r6 = fma(r11, W[11][3], r8)
			r8 = fma(r11, W[10][3], r7)
			r7 = fma(r11, W[9][3], r5)
			r5 = fma(r11, W[8][3], r9)
			r9 = (r6 + W[11][4])
			r6 = (r8 + W[10][4])
			r8 = (r7 + W[9][4])
			r7 = (r5 + W[8][4])
			r2 = r7
			r4 = r8
			r1 = r6
			r3 = r9
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

