-- oink.industries
-- lua source: lua/zarev/vp/za0396/ew0396_charge__arc_01.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32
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
			r9 = sqrt(r8)
			r10 = (r6 > 0.0)
			r6 = A.ScaleAttr[1]
			r11 = (r2 > 0.0)
			r2 = (r9 > 0.0)
			r9 = mn(0.0, r4)
			if r10 then
				r12 = rsq(r7)
				r7 = r12
			else
				r7 = 0
			end
			r12 = r7
			if (not r10) then
				r12 = 0
			end
			K[27] = r12
			if r11 then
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
			r8 = (r9 + (-0.0))
			r9 = clamp(r8, 0.0, 1.0)
			if (not r11) then
				r7 = 0
			end
			K[10] = r7
			if (not r2) then
				r5 = 0
			end
			K[9] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[30] = r6
			else
				K[30] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[25] = r6
			else
				K[25] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[20] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[24] = r9
			else
				K[24] = 0
			end
			if r10 then
				r10 = (r12 * D[10][1])
				K[27] = r10
			end
			if r11 then
				r11 = (r7 * D[10][2])
				K[10] = r11
			end
			if r2 then
				r11 = (r5 * D[10][3])
				K[9] = r11
			end
			if (not r2) then
				K[20] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[2]
			r11 = A.RandomAttr[3]
			r5 = (r4 * 2.0)
			r7 = floor(r5)
			r5 = (r7 < 0.0)
			r10 = (r5 and 1.0 or 0.0)
			r5 = (r3 + (-0.15000000596046448))
			r12 = (r7 > 0.0)
			r7 = (r12 and 1.0 or 0.0)
			r12 = (r3 + 0)
			r9 = (0.0 - r10)
			r10 = (r9 + r7)
			r7 = (r3 >= 0)
			r9 = (r7 and 1.0 or 0.0)
			r7 = (r3 + (-0.34000000357627869))
			r6 = fma(0.15789474509759635, r5, 0.47999998927116394)
			r13 = fma(0.15789474509759635, r5, 0.47999998927116394)
			r14 = fma(0.15789474509759635, r5, 0.47999998927116394)
			r5 = (r11 * 2.0)
			r15 = (r3 >= 0.15000000596046448)
			r16 = (r15 and 1.0 or 0.0)
			r15 = floor(r5)
			r5 = fma(r12, 0.73333320087857246, 0.37000000476837158)
			r17 = fma(r12, 0.73333320087857246, 0.37000000476837158)
			r18 = fma(r12, 0.73333320087857246, 0.37000000476837158)
			r12 = (r2 * 2.0)
			r19 = fma(r7, 0.062500065968683849, 0.50999999046325684)
			r20 = floor(r12)
			r12 = fma(r7, 0.062500065968683849, 0.50999999046325684)
			r21 = fma(r9, (-0.37000000476837158), 0.37000000476837158)
			r22 = fma(r9, (-0.37000000476837158), 0.37000000476837158)
			r23 = fma(r7, 0.062500065968683849, 0.50999999046325684)
			r7 = fma(r9, (-0.37000000476837158), 0.37000000476837158)
			r24 = (r3 + (-0.81999999284744263))
			r25 = (0.0 - r16)
			r26 = fma(r9, r25, r9)
			r9 = (r15 < 0.0)
			r25 = (r9 and 1.0 or 0.0)
			r9 = fma(r24, 0, 0.54000002145767212)
			r27 = fma(r24, 0, 0.54000002145767212)
			r28 = fma(r24, 0, 0.54000002145767212)
			r24 = fma(r5, r26, r21)
			r21 = (r4 + r2)
			r5 = (r2 + r11)
			r29 = (r15 > 0.0)
			r15 = (r29 and 1.0 or 0.0)
			r29 = fma(r17, r26, r22)
			r17 = (r20 < 0.0)
			r22 = (r17 and 1.0 or 0.0)
			r17 = fma(r18, r26, r7)
			r7 = fma(r21, 0.5, (-0.5))
			r21 = fma(r5, 0.5, (-0.5))
			r5 = (r20 > 0.0)
			r20 = (r5 and 1.0 or 0.0)
			r5 = (0.0 - r25)
			r25 = (r5 + r15)
			r15 = (r3 >= 0.34000000357627869)
			r5 = (r15 and 1.0 or 0.0)
			r15 = (r7 * 0)
			r7 = A.InitRotateAttr[1]
			r18 = A.InitRotateAttr[2]
			r26 = A.InitRotateAttr[3]
			r30 = (r21 * 0)
			r21 = (0.0 - r22)
			r22 = (r21 + r20)
			r20 = (r4 + r11)
			r21 = (r3 >= 0.81999999284744263)
			r31 = (r21 and 1.0 or 0.0)
			r21 = (0.0 - r5)
			r32 = fma(r16, r21, r16)
			r16 = fma(r15, 2.0, 0)
			r15 = fma(r30, 2.0, 0.01745329238474369)
			r30 = fma(r20, 0.5, (-0.5))
			r20 = (0.0 - r31)
			r21 = fma(r5, r20, r5)
			r20 = fma(r13, r32, r29)
			r13 = fma(r14, r32, r17)
			r17 = fma(r6, r32, r24)
			r32 = (r22 * 0)
			r22 = (r30 * 0)
			r30 = (r25 * 1)
			r25 = fma(r12, r21, r20)
			r20 = (r10 * 0)
			r10 = fma(r23, r21, r13)
			r23 = A.ScaleAttr[2]
			r13 = (r3 >= 1)
			r3 = (r13 and 1.0 or 0.0)
			r13 = fma(r22, 2.0, 0)
			r22 = fma(r19, r21, r17)
			r21 = (r15 * r30)
			r19 = (r32 * r7)
			r17 = (r16 * r32)
			r32 = (r13 * r20)
			r12 = (r30 * r18)
			r30 = (0.0 - r3)
			r6 = fma(r31, r30, r31)
			r30 = (r20 * r26)
			r20 = fma(r19, (-2.0), r7)
			r7 = fma(r17, (-2.0), r16)
			r16 = fma(r21, (-2.0), r15)
			r21 = fma(r12, (-2.0), r18)
			r18 = fma(r9, r6, r22)
			r9 = fma(r30, (-2.0), r26)
			r26 = (r4 + (-0.5))
			r4 = (r2 + (-0.5))
			r2 = (r11 + (-0.5))
			r11 = fma(r27, r6, r25)
			r27 = A.ScaleAttr[4]
			r25 = fma(r26, 6.2831854820251465, r20)
			r26 = fma(r4, 6.2831854820251465, r21)
			r21 = fma(r32, (-2.0), r13)
			r13 = fma(r28, r6, r10)
			r10 = A.ScaleAttr[3]
			r28 = fma(r2, 6.2831854820251465, r9)
			r9 = fma(r3, 0.54000002145767212, r11)
			r11 = (r1 + D[2][4])
			r2 = fma(r7, r1, r25)
			r7 = fma(r16, r1, r26)
			r16 = fma(r3, 0.54000002145767212, r13)
			r13 = fma(r21, r1, r28)
			r28 = A.LocalVecAttr[1]
			r21 = A.LocalVecAttr[2]
			r1 = A.LocalVecAttr[3]
			r26 = (r9 * r23)
			r23 = A.LocalPosAttr[1]
			r9 = A.LocalPosAttr[2]
			r25 = A.LocalPosAttr[3]
			r6 = (r11 * r11)
			r32 = fma(r3, 0.54000002145767212, r18)
			r18 = sin(r13)
			r3 = (r6 * 0)
			r6 = cos(r13)
			r13 = cos(r2)
			K[13] = (r26 * D[3][3])
			r26 = sin(r2)
			r2 = (r8 * r32)
			r32 = cos(r7)
			r8 = (r16 * r10)
			r16 = sin(r7)
			r7 = (r3 * 0.5)
			r10 = (r7 * 0)
			r7 = (r3 * 0.5)
			r4 = (r7 * 0)
			r7 = (r3 * 0.5)
			r3 = (r7 * (-1))
			K[21] = (r2 * D[3][2])
			r2 = fma(r11, r28, r4)
			K[7] = (r6 * r32)
			K[8] = (0.0 - r18)
			K[26] = (r8 * D[3][4])
			K[28] = (r6 * r13)
			r8 = (r13 * r32)
			r28 = (r26 * r16)
			r4 = (r13 * r16)
			r13 = (r26 * r32)
			K[12] = fma(r18, r8, r28)
			K[11] = (r6 * r16)
			K[14] = (r6 * r26)
			r6 = fma(r11, r21, r3)
			r21 = fma(r11, r1, r10)
			r10 = (0.0 - r13)
			K[16] = fma(r18, r4, r10)
			r10 = fma(r2, r27, r23)
			r23 = (0.0 - r4)
			K[19] = fma(r18, r13, r23)
			K[17] = fma(r18, r28, r8)
			r18 = fma(r6, r27, r9)
			r6 = (r10 * D[4][1])
			r9 = (r10 * D[6][1])
			r8 = fma(r21, r27, r25)
			r21 = (r10 * D[5][1])
			r10 = fma(r18, D[4][2], r6)
			r6 = fma(r18, D[6][2], r9)
			r9 = fma(r18, D[5][2], r21)
			r18 = fma(r8, D[4][3], r10)
			r10 = fma(r8, D[5][3], r9)
			K[15] = (r18 + D[4][4])
			r18 = fma(r8, D[6][3], r6)
			K[18] = (r10 + D[5][4])
			K[22] = (r18 + D[6][4])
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
			r8 = fma(0.5, 0.75, r6)
			r6 = fma(0.5, 0, r5)
			r5 = (K[13] * r8)
			r8 = (K[21] * r6)
			r6 = (r5 * K[8])
			r9 = fma(r8, K[7], r6)
			r6 = (K[26] * r7)
			r7 = (r5 * K[28])
			r10 = fma(r8, K[12], r7)
			r7 = fma(K[11], r6, r9)
			r9 = (r5 * K[14])
			r11 = fma(K[16], r6, r10)
			r10 = (0.0 + r7)
			r7 = (0.0 * r5)
			r5 = fma(r8, K[19], r9)
			r9 = (0.0 + r11)
			r11 = (r10 * K[29])
			r12 = fma(0.0, r8, r7)
			r8 = fma(K[17], r6, r5)
			r5 = fma(r9, K[23], r11)
			r11 = (r10 * K[30])
			r7 = (0.0 + r8)
			r8 = fma(0.0, r6, r12)
			r12 = (r10 * K[27])
			r10 = fma(r9, K[25], r11)
			r11 = fma(r7, K[20], r5)
			r5 = (r8 + 1.0)
			r8 = fma(r9, K[10], r12)
			r9 = fma(r7, K[24], r10)
			r10 = fma(K[15], r5, r11)
			r11 = fma(r7, K[9], r8)
			r7 = fma(K[18], r5, r9)
			r9 = (r10 * W[11][1])
			r8 = (r10 * W[10][1])
			r12 = (r10 * W[8][1])
			r6 = (r10 * W[9][1])
			r10 = fma(K[22], r5, r11)
			r5 = fma(r7, W[11][2], r9)
			r9 = fma(r7, W[10][2], r8)
			r8 = fma(r7, W[8][2], r12)
			r12 = fma(r7, W[9][2], r6)
			r6 = fma(r10, W[11][3], r5)
			r5 = fma(r10, W[10][3], r9)
			r9 = fma(r10, W[8][3], r8)
			r8 = fma(r10, W[9][3], r12)
			r10 = (r6 + W[11][4])
			r6 = (r5 + W[10][4])
			r5 = (r9 + W[8][4])
			r9 = (r8 + W[9][4])
			r3 = r5
			r4 = r9
			r1 = r6
			r2 = r10
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

