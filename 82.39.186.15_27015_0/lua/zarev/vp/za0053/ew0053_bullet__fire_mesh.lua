-- oink.industries
-- lua source: lua/zarev/vp/za0053/ew0053_bullet__fire_mesh.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35, r36, r37, r38, r39, r40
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
			K[14] = r5
			r8 = (r9 + r6)
			if r10 then
				r6 = (r12 * D[8][1])
				K[29] = r6
			else
				K[29] = 0
			end
			if r10 then
				r6 = (r12 * D[9][1])
				K[8] = r6
			else
				K[8] = 0
			end
			if r11 then
				r6 = (r7 * D[8][2])
				K[23] = r6
			else
				K[23] = 0
			end
			if r11 then
				r6 = (r7 * D[9][2])
				K[24] = r6
			else
				K[24] = 0
			end
			if r2 then
				r6 = (r5 * D[8][3])
				r9 = r6
			else
				r9 = 0
			end
			K[19] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[17] = r9
			else
				K[17] = 0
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
				K[14] = r11
			end
			if (not r2) then
				K[19] = 0
			end
			r2 = (1.0 / r3)
			r3 = (r1 * r2)
			r2 = A.RandomAttr[3]
			r11 = (r4 * 2.0)
			r5 = A.RandomAttr[2]
			r7 = floor(r11)
			r11 = (r7 < 0.0)
			r10 = (r11 and 1.0 or 0.0)
			r11 = (r2 * 2.0)
			r12 = floor(r11)
			r11 = (r5 * 2.0)
			r9 = (r7 > 0.0)
			r7 = (r9 and 1.0 or 0.0)
			r9 = floor(r11)
			r11 = (r3 + 0)
			r6 = (r3 >= 0)
			r13 = (r6 and 1.0 or 0.0)
			r6 = (r3 + (-0.079999998211860657))
			r14 = (r4 + r5)
			r15 = (r3 + (-0.17000000178813934))
			r16 = fma(r11, 5.6250007217750122, 1)
			r17 = (r12 < 0.0)
			r18 = (r17 and 1.0 or 0.0)
			r17 = fma(r11, 5.6250007217750122, 1)
			r19 = fma(r11, 5.6250007217750122, 1)
			r11 = (r3 + (-0.55000001192092896))
			r20 = fma(2.4666668454806118, r15, 1.8500000238418579)
			r21 = fma(2.4666668454806118, r15, 1.8500000238418579)
			r22 = fma(2.4666668454806118, r15, 1.8500000238418579)
			r15 = fma(r13, (-1), 1)
			r23 = (r12 > 0.0)
			r12 = (r23 and 1.0 or 0.0)
			r23 = (r9 < 0.0)
			r24 = (r23 and 1.0 or 0.0)
			r23 = fma(0.88888912436403489, r11, 2.5999999046325684)
			r25 = (r9 > 0.0)
			r9 = (r25 and 1.0 or 0.0)
			r25 = fma(0.88888912436403489, r11, 2.5999999046325684)
			r26 = (0.0 - r18)
			r18 = (r26 + r12)
			r26 = fma(0.88888912436403489, r11, 2.5999999046325684)
			r11 = (r3 >= 0.079999998211860657)
			r12 = (r11 and 1.0 or 0.0)
			r11 = fma(r13, (-1), 1)
			r27 = (0.0 - r24)
			r24 = (r27 + r9)
			r27 = fma(4.4444440029285746, r6, 1.4500000476837158)
			r9 = fma(4.4444440029285746, r6, 1.4500000476837158)
			r28 = fma(4.4444440029285746, r6, 1.4500000476837158)
			r6 = fma(r13, (-1), 1)
			r29 = (0.0 - r12)
			r30 = fma(r13, r29, r13)
			r29 = (r3 + (-0.31999999284744263))
			r13 = (r1 * (-0.029146317580716615))
			r31 = (r5 + r2)
			r32 = (r4 + r2)
			r33 = fma(r14, 0.5, (-0.5))
			r14 = fma(r16, r30, r6)
			r16 = fma(r29, 1.6521732369984141, 2.2200000286102295)
			r6 = fma(r29, 1.6521732369984141, 2.2200000286102295)
			r34 = fma(r29, 1.6521732369984141, 2.2200000286102295)
			r29 = fma(r31, 0.5, (-0.5))
			r31 = A.InitRotateAttr[1]
			r35 = A.InitRotateAttr[2]
			r36 = A.InitRotateAttr[3]
			r37 = fma(r32, 0.5, (-0.5))
			r32 = exp2(r13)
			r13 = (r3 >= 0.17000000178813934)
			r38 = (r13 and 1.0 or 0.0)
			r13 = (r33 * 0)
			r33 = (r29 * 0)
			r29 = (r3 >= 0.31999999284744263)
			r39 = (r29 and 1.0 or 0.0)
			r29 = (r37 * 0)
			r37 = (0.0 - r38)
			r40 = fma(r12, r37, r12)
			r37 = fma(r17, r30, r15)
			r15 = fma(r13, 2.0, 0)
			r13 = (r24 * 0)
			r24 = fma(r33, 2.0, 0)
			r33 = fma(r29, 2.0, 0.01745329238474369)
			r29 = (0.0 - r39)
			r17 = fma(r38, r29, r38)
			r38 = fma(r9, r40, r37)
			r9 = (r18 * 0)
			r18 = (r15 * r13)
			r37 = (0.0 - r10)
			r10 = (r37 + r7)
			r7 = fma(r19, r30, r11)
			r30 = A.ScaleAttr[3]
			r19 = fma(r27, r40, r14)
			r14 = fma(r21, r17, r38)
			r21 = fma(r32, (-50.000047683761295), 50.000047683761295)
			r32 = fma(r18, (-2.0), r15)
			r18 = (r24 * r9)
			r15 = (r10 * 0)
			r10 = (r9 * r35)
			r9 = fma(r28, r40, r7)
			r28 = (r3 >= 0.55000001192092896)
			r7 = (r28 and 1.0 or 0.0)
			r28 = (r13 * r31)
			r13 = fma(r20, r17, r19)
			r20 = (r33 * r15)
			r19 = fma(r10, (-2.0), r35)
			r10 = (r15 * r36)
			r15 = (r3 >= 1)
			r3 = (r15 and 1.0 or 0.0)
			r15 = fma(r22, r17, r9)
			r22 = (0.0 - r7)
			r9 = fma(r39, r22, r39)
			r39 = fma(r28, (-2.0), r31)
			r31 = A.ScaleAttr[2]
			r28 = (r4 + (-0.5))
			r4 = fma(r20, (-2.0), r33)
			r20 = fma(r10, (-2.0), r36)
			r10 = fma(r18, (-2.0), r24)
			r18 = (r2 + (-0.5))
			r2 = (0.0 - r3)
			r24 = fma(r7, r2, r7)
			r2 = fma(r34, r9, r15)
			r15 = fma(r28, 0.034906584769487381, r39)
			r28 = (r5 + (-0.5))
			r5 = fma(r6, r9, r14)
			r6 = fma(r18, 1.5707963705062866, r20)
			r18 = fma(r16, r9, r13)
			r16 = fma(r26, r24, r2)
			r2 = fma(r28, 0, r19)
			r28 = fma(r25, r24, r5)
			r25 = A.ScaleAttr[4]
			r5 = fma(r4, r21, r6)
			r6 = fma(r32, r21, r15)
			r15 = fma(r23, r24, r18)
			r23 = fma(r10, r21, r2)
			r2 = fma(r3, 3, r28)
			r28 = fma(r3, 3, r16)
			r16 = A.LocalPosAttr[1]
			r10 = A.LocalPosAttr[2]
			r21 = A.LocalPosAttr[3]
			r24 = fma(r3, 3, r15)
			r3 = cos(r6)
			r15 = sin(r6)
			r6 = (r2 * r31)
			r31 = A.LocalVecAttr[1]
			r2 = A.LocalVecAttr[2]
			r18 = A.LocalVecAttr[3]
			r32 = (r1 + D[2][4])
			r1 = cos(r5)
			r4 = (r28 * r30)
			r30 = sin(r5)
			r5 = sin(r23)
			K[20] = (r6 * D[3][3])
			r6 = cos(r23)
			r23 = (r8 * r24)
			r8 = (r15 * r1)
			r24 = (r3 * r30)
			K[9] = (r23 * D[3][2])
			r23 = (r30 * r15)
			r28 = (r3 * r1)
			r19 = (0.0 - r24)
			K[26] = fma(r5, r8, r19)
			r19 = ((-1/0) * r32)
			r26 = exp2(r19)
			r19 = fma((-0), r26, 0)
			r26 = (0.0 - r19)
			r19 = (r26 + r32)
			r26 = (r19 * 1)
			r19 = (r26 * 0)
			r26 = (r19 * 0)
			r13 = (r19 * (-1))
			r9 = (r19 * 0)
			r19 = ((-1/0) * r32)
			r32 = exp2(r19)
			r19 = fma(r32, (-1), 1)
			K[22] = (r4 * D[3][4])
			K[21] = (r6 * r1)
			K[28] = fma(r5, r23, r28)
			K[25] = fma(r5, r28, r23)
			K[7] = (r6 * r30)
			K[30] = (r6 * r15)
			r15 = fma(r19, r31, r26)
			r31 = fma(r19, r18, r9)
			r18 = (0.0 - r8)
			K[11] = fma(r5, r24, r18)
			r18 = fma(r19, r2, r13)
			r19 = fma(r15, r25, r16)
			K[12] = (0.0 - r5)
			r5 = fma(r18, r25, r10)
			K[18] = (r6 * r3)
			r3 = (r19 * D[4][1])
			r6 = (r19 * D[6][1])
			r18 = fma(r31, r25, r21)
			r21 = (r19 * D[5][1])
			r19 = fma(r5, D[4][2], r3)
			r3 = fma(r5, D[6][2], r6)
			r6 = fma(r5, D[5][2], r21)
			r5 = fma(r18, D[4][3], r19)
			r19 = fma(r18, D[5][3], r6)
			K[16] = (r5 + D[4][4])
			r5 = fma(r18, D[6][3], r3)
			K[13] = (r19 + D[5][4])
			K[15] = (r5 + D[6][4])
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14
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
			r8 = fma(0.5, (-1), r6)
			r6 = fma(0.5, (-0.10000000149011612), r5)
			r5 = (K[20] * r8)
			r8 = (K[9] * r6)
			r6 = (r5 * K[26])
			r9 = (K[22] * r7)
			r7 = (r5 * K[28])
			r10 = fma(r8, K[21], r6)
			r6 = (r5 * K[30])
			r11 = fma(r8, K[7], r7)
			r7 = fma(K[25], r9, r10)
			r10 = (0.0 * r5)
			r5 = fma(r8, K[12], r6)
			r6 = fma(K[11], r9, r11)
			r11 = (0.0 + r7)
			r7 = (0.0 + r6)
			r6 = (r11 * K[29])
			r12 = fma(0.0, r8, r10)
			r8 = fma(K[18], r9, r5)
			r5 = fma(r7, K[23], r6)
			r6 = (r11 * K[8])
			r10 = (0.0 + r8)
			r8 = fma(0.0, r9, r12)
			r12 = (r11 * K[27])
			r11 = fma(r7, K[24], r6)
			r6 = fma(r10, K[19], r5)
			r5 = (r8 + 1.0)
			r8 = fma(r7, K[10], r12)
			r7 = fma(r10, K[17], r11)
			r11 = fma(K[16], r5, r6)
			r6 = fma(r10, K[14], r8)
			r8 = fma(K[13], r5, r7)
			r7 = (r11 * W[0][1])
			r10 = (r11 * W[1][1])
			r12 = fma(K[15], r5, r6)
			r6 = (r11 * W[2][1])
			r5 = (r11 * W[9][1])
			r9 = fma(r8, W[0][2], r7)
			r7 = fma(r8, W[1][2], r10)
			r10 = (r11 * W[3][1])
			r13 = fma(r8, W[2][2], r6)
			r6 = fma(r8, W[9][2], r5)
			r5 = fma(r12, W[0][3], r9)
			r9 = fma(r12, W[1][3], r7)
			r7 = fma(r8, W[3][2], r10)
			r10 = fma(r12, W[2][3], r13)
			r13 = fma(r12, W[9][3], r6)
			r6 = (r5 + W[0][4])
			r5 = (r9 + W[1][4])
			r9 = fma(r12, W[3][3], r7)
			r7 = (r10 + W[2][4])
			r10 = (r13 + W[9][4])
			r13 = (r6 * W[7][1])
			r14 = (r6 * W[6][1])
			r6 = (r9 + W[3][4])
			r9 = (r7 + 0.10000000149011612)
			r7 = fma(r5, W[7][2], r13)
			r13 = fma(r5, W[6][2], r14)
			r14 = (r11 * W[11][1])
			r5 = (r11 * W[8][1])
			r11 = fma(r9, W[7][3], r7)
			r7 = fma(r9, W[6][3], r13)
			r9 = fma(r8, W[11][2], r14)
			r14 = fma(r8, W[8][2], r5)
			r8 = fma(r6, W[7][4], r11)
			r11 = fma(r6, W[6][4], r7)
			r7 = (1.0 / r8)
			r8 = fma(r12, W[11][3], r9)
			r9 = fma(r12, W[8][3], r14)
			r14 = (r8 + W[11][4])
			r8 = (r9 + W[8][4])
			r9 = (r11 * r7)
			r7 = (r9 * r14)
			r3 = r8
			r4 = r10
			r1 = r7
			r2 = r14
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

