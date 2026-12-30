-- oink.industries
-- lua source: lua/zarev/vp/za0583/ew0583_bullet_up__smoke_deka_parts.lua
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
			r9 = A.ScaleAttr[1]
			r10 = sqrt(r8)
			r11 = (r5 > 0.0)
			r5 = (r2 > 0.0)
			r2 = (r10 > 0.0)
			if r11 then
				r10 = rsq(r7)
				r7 = r10
			else
				r7 = 0
			end
			r10 = mn(0.0, r4)
			r12 = r7
			if r5 then
				r13 = rsq(r6)
				r6 = r13
			else
				r6 = 0
			end
			r13 = r6
			if (not r5) then
				r13 = 0
			end
			K[25] = r13
			if r2 then
				r6 = rsq(r8)
				r8 = r6
			else
				r8 = 0
			end
			r6 = (r10 + (-0.0))
			r10 = clamp(r6, 0.0, 1.0)
			r6 = r8
			if r11 then
				r14 = (r7 * D[8][2])
				r15 = r14
			else
				r15 = 0
			end
			K[14] = r15
			if r5 then
				r15 = (r13 * D[8][1])
				r14 = r15
			else
				r14 = 0
			end
			K[27] = r14
			if r5 then
				r14 = (r13 * D[9][1])
				K[7] = r14
			else
				K[7] = 0
			end
			if r11 then
				r14 = (r7 * D[9][2])
				r15 = r14
			else
				r15 = 0
			end
			K[23] = r15
			if r5 then
				r15 = (r13 * D[10][1])
				K[25] = r15
			end
			r15 = (r10 + r9)
			if r11 then
				r10 = (r7 * D[10][2])
				r12 = r10
			end
			K[22] = r12
			if (not r5) then
				K[27] = 0
			end
			if (not r11) then
				K[22] = 0
			end
			if (not r11) then
				K[23] = 0
			end
			if (not r11) then
				K[14] = 0
			end
			if r2 then
				r11 = (r8 * D[8][3])
				r5 = r11
			else
				r5 = 0
			end
			K[20] = r5
			if r2 then
				r5 = (r8 * D[9][3])
				r11 = r5
			else
				r11 = 0
			end
			K[19] = r11
			if r2 then
				r11 = (r8 * D[10][3])
				r6 = r11
			end
			K[13] = r6
			if (not r2) then
				K[13] = 0
			end
			if (not r2) then
				K[19] = 0
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r6 = (r4 * 2.0)
			r11 = floor(r6)
			r6 = A.RandomAttr[3]
			r8 = (r2 * 2.0)
			r5 = (r6 * 2.0)
			r12 = floor(r8)
			r8 = (r11 < 0.0)
			r10 = (r8 and 1.0 or 0.0)
			r8 = floor(r5)
			r5 = (r11 > 0.0)
			r11 = (r5 and 1.0 or 0.0)
			r5 = (r3 + (-0.23999999463558197))
			r7 = (r3 + 0)
			r9 = (0.0 - r10)
			r10 = (r9 + r11)
			r11 = (r3 + (-0.88999998569488525))
			r9 = fma(1.06666690508526, r5, 0.76999998092651367)
			r13 = fma(1.06666690508526, r5, 0.76999998092651367)
			r14 = fma(1.06666690508526, r5, 0.76999998092651367)
			r5 = (r3 + (-0.38999998569488525))
			r16 = fma(3.2083333255723119, r7, 0)
			r17 = fma(3.2083333255723119, r7, 0)
			r18 = fma(3.2083333255723119, r7, 0)
			r7 = (r3 + (-0.63999998569488525))
			r19 = (r12 < 0.0)
			r20 = (r19 and 1.0 or 0.0)
			r19 = (r12 > 0.0)
			r12 = (r19 and 1.0 or 0.0)
			r19 = fma((-0.20000004768371582), r5, 0.93000000715255737)
			r21 = (r8 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = (r3 >= 0)
			r23 = (r21 and 1.0 or 0.0)
			r21 = fma((-0.20000004768371582), r5, 0.93000000715255737)
			r24 = (r8 > 0.0)
			r8 = (r24 and 1.0 or 0.0)
			r24 = fma((-0.20000004768371582), r5, 0.93000000715255737)
			r5 = (r3 >= 0.23999999463558197)
			r25 = (r5 and 1.0 or 0.0)
			r5 = fma((-0.87999987602233887), r7, 0.87999999523162842)
			r26 = fma((-5.999999458139663), r11, 0.6600000262260437)
			r27 = fma((-5.999999458139663), r11, 0.6600000262260437)
			r28 = fma((-5.999999458139663), r11, 0.6600000262260437)
			r11 = fma(r23, 0, 0)
			r29 = fma(r23, 0, 0)
			r30 = fma(r23, 0, 0)
			r31 = fma((-0.87999987602233887), r7, 0.87999999523162842)
			r32 = fma((-0.87999987602233887), r7, 0.87999999523162842)
			r7 = (0.0 - r22)
			r22 = (r7 + r8)
			r7 = (0.0 - r25)
			r8 = fma(r23, r7, r23)
			r23 = (r4 + r2)
			r7 = (r2 + r6)
			r33 = (r1 * (-0.043943305035189187))
			r1 = (r4 + r6)
			r34 = fma(r16, r8, r11)
			r11 = (r3 >= 0.38999998569488525)
			r16 = (r11 and 1.0 or 0.0)
			r11 = fma(r23, 0.5, (-0.5))
			r23 = fma(r7, 0.5, (-0.5))
			r7 = (0.0 - r20)
			r20 = (r7 + r12)
			r7 = fma(r1, 0.5, (-0.5))
			r1 = exp2(r33)
			r33 = (r11 * 0)
			r11 = (r23 * 0)
			r23 = A.InitRotateAttr[1]
			r12 = A.InitRotateAttr[2]
			r35 = A.InitRotateAttr[3]
			r36 = (r3 >= 0.63999998569488525)
			r37 = (r36 and 1.0 or 0.0)
			r36 = (0.0 - r16)
			r38 = fma(r25, r36, r25)
			r25 = (r7 * 0)
			r7 = fma(r17, r8, r29)
			r29 = (r20 * 0)
			r20 = fma(r33, 2.0, 0.034906584769487381)
			r33 = (r10 * 0)
			r10 = fma(r9, r38, r34)
			r34 = fma(r25, 2.0, 0.034906584769487381)
			r25 = (0.0 - r37)
			r9 = fma(r16, r25, r16)
			r16 = fma(r13, r38, r7)
			r7 = (r3 >= 0.88999998569488525)
			r13 = (r7 and 1.0 or 0.0)
			r7 = (r20 * r29)
			r25 = fma(r11, 2.0, 0.034906584769487381)
			r11 = (r22 * 0)
			r22 = (r34 * r33)
			r17 = fma(r21, r9, r10)
			r10 = (0.0 - r13)
			r21 = fma(r37, r10, r37)
			r10 = fma(r7, (-2.0), r20)
			r20 = fma(r19, r9, r16)
			r16 = (r25 * r11)
			r19 = (r29 * r23)
			r29 = (r33 * r35)
			r33 = (r11 * r12)
			r11 = fma(r18, r8, r30)
			r8 = fma(r19, (-2.0), r23)
			r23 = fma(r29, (-2.0), r35)
			r29 = (r6 + (-0.5))
			r6 = fma(r31, r21, r17)
			r31 = A.ScaleAttr[2]
			r17 = fma(r32, r21, r20)
			r32 = (r3 >= 1)
			r3 = (r32 and 1.0 or 0.0)
			r32 = fma(r33, (-2.0), r12)
			r12 = fma(r14, r38, r11)
			r38 = A.ScaleAttr[3]
			r11 = fma(r29, 0, r23)
			r23 = (0.0 - r3)
			r29 = fma(r13, r23, r13)
			r13 = fma(r22, (-2.0), r34)
			r34 = (r2 + (-0.5))
			r2 = (r4 + (-0.5))
			r4 = fma(r24, r9, r12)
			r9 = fma(r27, r29, r17)
			r17 = fma(r1, (-33.33336512250753), 33.33336512250753)
			r1 = fma(r16, (-2.0), r25)
			r16 = fma(r34, 0, r32)
			r32 = fma(r2, 6.2831854820251465, r8)
			r8 = fma(r5, r21, r4)
			r4 = fma(r26, r29, r6)
			r6 = fma(r3, 0, r9)
			r9 = fma(r13, r17, r11)
			r13 = fma(r1, r17, r16)
			r1 = fma(r10, r17, r32)
			r17 = fma(r28, r29, r8)
			r8 = fma(r3, 0, r4)
			r4 = (r6 * r31)
			r6 = cos(r9)
			r31 = fma(r3, 0, r17)
			r3 = sin(r9)
			r9 = cos(r13)
			r17 = sin(r13)
			r13 = (r15 * r8)
			r15 = sin(r1)
			r8 = cos(r1)
			K[12] = (r4 * D[3][3])
			r4 = A.LocalPosAttr[1]
			r1 = A.LocalPosAttr[2]
			r29 = A.LocalPosAttr[3]
			r28 = (r31 * r38)
			K[24] = (r13 * D[3][2])
			K[18] = (r28 * D[3][4])
			K[21] = (r6 * r9)
			r28 = (r9 * r15)
			K[30] = (r6 * r15)
			r13 = (r9 * r8)
			r9 = (r17 * r15)
			K[28] = (r6 * r8)
			K[26] = (0.0 - r3)
			r15 = (r17 * r8)
			K[29] = (r6 * r17)
			K[10] = fma(r3, r13, r9)
			K[8] = fma(r3, r9, r13)
			r13 = (0.0 - r15)
			K[9] = fma(r3, r28, r13)
			r13 = (0.0 - r28)
			K[15] = fma(r3, r15, r13)
			r13 = (r4 * D[6][1])
			r15 = (r4 * D[4][1])
			r3 = (r4 * D[5][1])
			r4 = fma(r1, D[6][2], r13)
			r13 = fma(r1, D[4][2], r15)
			r15 = fma(r1, D[5][2], r3)
			r3 = fma(r29, D[4][3], r13)
			r13 = fma(r29, D[5][3], r15)
			K[17] = (r3 + D[4][4])
			r3 = fma(r29, D[6][3], r4)
			K[11] = (r13 + D[5][4])
			K[16] = (r3 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13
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
			r5 = fma(0.5, 0, r6)
			r6 = (K[12] * r5)
			r5 = (K[24] * r8)
			r8 = (r6 * K[26])
			r9 = (K[18] * r7)
			r7 = (r6 * K[28])
			r10 = fma(r5, K[21], r8)
			r8 = (r6 * K[30])
			r11 = fma(r5, K[10], r7)
			r7 = fma(K[29], r9, r10)
			r10 = (0.0 * r6)
			r6 = fma(r5, K[9], r8)
			r8 = fma(K[15], r9, r11)
			r11 = (0.0 + r7)
			r7 = fma(0.0, r5, r10)
			r10 = fma(K[8], r9, r6)
			r6 = (0.0 + r8)
			r8 = (r11 * K[27])
			r5 = fma(0.0, r9, r7)
			r7 = (0.0 + r10)
			r10 = (r11 * K[7])
			r9 = fma(r6, K[14], r8)
			r8 = (r11 * K[25])
			r11 = (r5 + 1.0)
			r5 = fma(r6, K[23], r10)
			r10 = fma(r7, K[20], r9)
			r9 = fma(r6, K[22], r8)
			r8 = fma(r7, K[19], r5)
			r5 = fma(K[17], r11, r10)
			r10 = fma(r7, K[13], r9)
			r9 = fma(K[11], r11, r8)
			r8 = (r5 * W[0][1])
			r7 = fma(K[16], r11, r10)
			r10 = (r5 * W[2][1])
			r11 = (r5 * W[1][1])
			r6 = fma(r9, W[0][2], r8)
			r8 = fma(r9, W[2][2], r10)
			r10 = fma(r9, W[1][2], r11)
			r11 = fma(r7, W[0][3], r6)
			r6 = (r5 * W[3][1])
			r12 = fma(r7, W[2][3], r8)
			r8 = fma(r7, W[1][3], r10)
			r10 = (r11 + W[0][4])
			r11 = fma(r9, W[3][2], r6)
			r6 = (r12 + W[2][4])
			r12 = (r8 + W[1][4])
			r8 = (r10 * W[7][1])
			r13 = (r10 * W[6][1])
			r10 = fma(r7, W[3][3], r11)
			r11 = (r6 + 0.69999998807907104)
			r6 = fma(r12, W[7][2], r8)
			r8 = fma(r12, W[6][2], r13)
			r13 = (r10 + W[3][4])
			r10 = (r5 * W[11][1])
			r12 = fma(r11, W[7][3], r6)
			r6 = fma(r11, W[6][3], r8)
			r8 = (r5 * W[9][1])
			r11 = (r5 * W[8][1])
			r5 = fma(r9, W[11][2], r10)
			r10 = fma(r13, W[7][4], r12)
			r12 = (1.0 / r10)
			r10 = fma(r9, W[9][2], r8)
			r8 = fma(r9, W[8][2], r11)
			r11 = fma(r13, W[6][4], r6)
			r13 = fma(r7, W[11][3], r5)
			r5 = fma(r7, W[9][3], r10)
			r10 = fma(r7, W[8][3], r8)
			r8 = (r13 + W[11][4])
			r3 = r8
			r13 = (r11 * r12)
			r11 = (r5 + W[9][4])
			r5 = (r10 + W[8][4])
			r2 = r5
			r4 = r11
			r11 = (r13 * r8)
			r1 = r11
		end
	end
	return r2, r4, r1, r3
end
return {pre = pre, vert = vert}

