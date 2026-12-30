-- oink.industries
-- lua source: lua/zarev/vp/za0555/ew0555_voice__glow.lua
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
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15, r16, r17, r18, r19, r20, r21, r22, r23, r24, r25, r26, r27, r28, r29, r30, r31, r32, r33, r34, r35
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
			K[27] = r12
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
			K[26] = r7
			if (not r2) then
				r5 = 0
			end
			K[21] = r5
			r8 = (r10 + r9)
			if r11 then
				r10 = (r12 * D[8][1])
				K[29] = r10
			else
				K[29] = 0
			end
			if r11 then
				r10 = (r12 * D[9][1])
				K[8] = r10
			else
				K[8] = 0
			end
			if r6 then
				r10 = (r7 * D[8][2])
				K[23] = r10
			else
				K[23] = 0
			end
			if r6 then
				r10 = (r7 * D[9][2])
				K[7] = r10
			else
				K[7] = 0
			end
			if r2 then
				r10 = (r5 * D[8][3])
				r9 = r10
			else
				r9 = 0
			end
			K[24] = r9
			if r2 then
				r9 = (r5 * D[9][3])
				K[13] = r9
			else
				K[13] = 0
			end
			if r11 then
				r11 = (r12 * D[10][1])
				K[27] = r11
			end
			if r6 then
				r6 = (r7 * D[10][2])
				K[26] = r6
			end
			if r2 then
				r6 = (r5 * D[10][3])
				K[21] = r6
			end
			if (not r2) then
				K[24] = 0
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
			r11 = (r2 * 2.0)
			r10 = floor(r11)
			r11 = (r6 * 2.0)
			r13 = floor(r11)
			r11 = (r3 + 0)
			r14 = (r9 < 0.0)
			r15 = (r14 and 1.0 or 0.0)
			r14 = (r3 + (-0.20000000298023224))
			r16 = (r9 > 0.0)
			r9 = (r16 and 1.0 or 0.0)
			r16 = fma(r11, 1.2500002793967682, 0.95999997854232788)
			r17 = fma(r11, 1.2500002793967682, 0.95999997854232788)
			r18 = fma(r11, 1.2500002793967682, 0.95999997854232788)
			r11 = (r3 + (-0.40999999642372131))
			r19 = (0.0 - r15)
			r15 = (r19 + r9)
			r9 = fma(0.80952363043955378, r14, 1.2100000381469727)
			r19 = fma(0.80952363043955378, r14, 1.2100000381469727)
			r20 = fma(0.80952363043955378, r14, 1.2100000381469727)
			r14 = (r3 + (-0.64999997615814209))
			r21 = (r10 < 0.0)
			r22 = (r21 and 1.0 or 0.0)
			r21 = fma(0.66666658388243083, r11, 1.3799999952316284)
			r23 = (r10 > 0.0)
			r10 = (r23 and 1.0 or 0.0)
			r23 = fma(0.66666658388243083, r11, 1.3799999952316284)
			r24 = fma(0.66666658388243083, r11, 1.3799999952316284)
			r11 = (r3 >= 0)
			r25 = (r11 and 1.0 or 0.0)
			r11 = (r13 < 0.0)
			r26 = (r11 and 1.0 or 0.0)
			r11 = (0.0 - r22)
			r22 = (r11 + r10)
			r11 = (r13 > 0.0)
			r13 = (r11 and 1.0 or 0.0)
			r11 = (r3 >= 0.20000000298023224)
			r10 = (r11 and 1.0 or 0.0)
			r11 = fma(r14, 0.20000013623917878, 1.5399999618530273)
			r27 = fma(r14, 0.20000013623917878, 1.5399999618530273)
			r28 = fma(r14, 0.20000013623917878, 1.5399999618530273)
			r14 = fma(r25, (-0.95999997854232788), 0.95999997854232788)
			r29 = (0.0 - r26)
			r26 = (r29 + r13)
			r29 = fma(r25, (-0.95999997854232788), 0.95999997854232788)
			r13 = fma(r25, (-0.95999997854232788), 0.95999997854232788)
			r30 = (0.0 - r10)
			r31 = fma(r25, r30, r25)
			r25 = (r12 * 0)
			r12 = (r5 * 0)
			r5 = (r7 * 0)
			r7 = (r3 >= 0.40999999642372131)
			r30 = (r7 and 1.0 or 0.0)
			r7 = fma(r25, 2.0, 0)
			r25 = fma(r12, 2.0, 0)
			r12 = fma(r5, 2.0, 0)
			r5 = fma(r17, r31, r14)
			r17 = (0.0 - r30)
			r14 = fma(r10, r17, r10)
			r17 = fma(r16, r31, r29)
			r29 = fma(r18, r31, r13)
			r13 = A.InitRotateAttr[1]
			r31 = A.InitRotateAttr[2]
			r18 = A.InitRotateAttr[3]
			r16 = (r3 >= 0.64999997615814209)
			r10 = (r16 and 1.0 or 0.0)
			r16 = (r22 * 0)
			r22 = (r26 * 0)
			r26 = (r15 * 0)
			r15 = fma(r20, r14, r29)
			r20 = A.ScaleAttr[3]
			r29 = (0.0 - r10)
			r32 = fma(r30, r29, r30)
			r30 = fma(r19, r14, r5)
			r5 = A.ScaleAttr[4]
			r19 = (r7 * r16)
			r29 = (r25 * r22)
			r33 = fma(r9, r14, r17)
			r9 = A.ScaleAttr[2]
			r17 = fma(r24, r32, r15)
			r24 = fma(r23, r32, r30)
			r23 = fma(r19, (-2.0), r7)
			r7 = fma(r29, (-2.0), r25)
			r25 = fma(r21, r32, r33)
			r21 = A.LocalVecAttr[1]
			r33 = A.LocalVecAttr[2]
			r32 = A.LocalVecAttr[3]
			r29 = (r3 >= 1)
			r3 = (r29 and 1.0 or 0.0)
			r29 = A.LocalPosAttr[1]
			r19 = A.LocalPosAttr[2]
			r30 = A.LocalPosAttr[3]
			r15 = (r1 + D[2][4])
			r14 = (r22 * r31)
			r22 = (r16 * r13)
			r16 = (r12 * r26)
			r34 = (r26 * r18)
			r26 = (0.0 - r3)
			r35 = fma(r10, r26, r10)
			r10 = fma(r14, (-2.0), r31)
			r31 = fma(r22, (-2.0), r13)
			r22 = fma(r16, (-2.0), r12)
			r12 = fma(r34, (-2.0), r18)
			r18 = fma(r11, r35, r25)
			r25 = fma(r27, r35, r24)
			r27 = fma(r28, r35, r17)
			r35 = (r4 + (-0.5))
			r4 = (r6 + (-0.5))
			r6 = (r2 + (-0.5))
			r2 = ((-0.4941091138712787) * r15)
			r17 = exp2(r2)
			r2 = fma((-2.9197903448828897), r17, 2.9197903448828897)
			r17 = (0.0 - r2)
			r2 = (r17 + r15)
			r17 = (r2 * 3.4482756069242506)
			r2 = (r17 * 0)
			r17 = (r2 * 0)
			r28 = (r2 * 0)
			r24 = (r2 * 1)
			r2 = ((-0.4941091138712787) * r15)
			r15 = exp2(r2)
			r2 = fma(r15, (-3.4482756069242506), 3.4482756069242506)
			r15 = fma(r35, 0, r31)
			r35 = fma(r6, 0, r10)
			r6 = fma(r2, r21, r17)
			r21 = fma(r3, 1.6100000143051147, r18)
			r18 = fma(r4, 0, r12)
			r4 = fma(r3, 1.6100000143051147, r25)
			r25 = fma(r23, r1, r15)
			r15 = fma(r7, r1, r35)
			r7 = fma(r3, 1.6100000143051147, r27)
			r3 = fma(r2, r33, r28)
			r33 = fma(r2, r32, r24)
			r32 = (r8 * r21)
			r8 = fma(r22, r1, r18)
			r18 = fma(r6, r5, r29)
			r6 = (r4 * r9)
			r9 = (r7 * r20)
			r7 = cos(r25)
			r20 = sin(r25)
			r25 = (r18 * D[6][1])
			r4 = cos(r15)
			r29 = sin(r15)
			r15 = (r18 * D[4][1])
			K[25] = sin(r8)
			r22 = fma(r3, r5, r19)
			r3 = cos(r8)
			r8 = (r18 * D[5][1])
			K[11] = (r9 * D[3][4])
			K[10] = (r32 * D[3][2])
			K[9] = (r6 * D[3][3])
			r6 = fma(r33, r5, r30)
			r30 = fma(r22, D[6][2], r25)
			r25 = fma(r22, D[4][2], r15)
			r15 = fma(r22, D[5][2], r8)
			r8 = (r7 * r4)
			r22 = (r20 * r29)
			r33 = (r7 * r29)
			r5 = (r20 * r4)
			K[30] = (r3 * r7)
			K[15] = (r3 * r20)
			K[20] = fma(K[25], r22, r8)
			K[19] = fma(K[25], r8, r22)
			r8 = (0.0 - r33)
			K[17] = fma(K[25], r5, r8)
			r8 = (0.0 - r5)
			r5 = fma(K[25], r33, r8)
			K[28] = (r3 * r4)
			r4 = fma(r6, D[6][3], r30)
			r30 = (r3 * r29)
			r3 = fma(r6, D[4][3], r25)
			r25 = fma(r6, D[5][3], r15)
			K[12] = (0.0 - r30)
			K[16] = (0.0 - r5)
			K[22] = (r3 + D[4][4])
			K[14] = (r25 + D[5][4])
			K[18] = (r4 + D[6][4])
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
			r5 = fma(0.5, 0, r6)
			r6 = (K[11] * r7)
			r7 = (K[10] * r8)
			r8 = (K[9] * r5)
			r5 = (0.0 - r6)
			r9 = (K[25] * r5)
			r5 = (K[30] * r6)
			r10 = fma(r7, K[28], r9)
			r9 = (K[15] * r6)
			r11 = (0.0 * r6)
			r6 = fma(K[19], r7, r5)
			r5 = fma(r8, K[12], r10)
			r10 = fma(r7, K[17], r9)
			r9 = fma(0.0, r7, r11)
			r7 = fma(r8, K[16], r6)
			r6 = (0.0 + r5)
			r5 = (0.0 - r8)
			r11 = fma(K[20], r5, r10)
			r10 = (0.0 - r8)
			r8 = fma(0.0, r10, r9)
			r9 = (0.0 + r7)
			r7 = (r6 * K[29])
			r10 = (r6 * K[27])
			r5 = (r6 * K[8])
			r6 = (0.0 + r11)
			r11 = fma(r9, K[23], r7)
			r7 = fma(r9, K[26], r10)
			r10 = fma(r9, K[7], r5)
			r5 = (r8 + 1.0)
			r8 = fma(r6, K[24], r11)
			r11 = fma(r6, K[13], r10)
			r10 = fma(K[22], r5, r8)
			r8 = fma(r6, K[21], r7)
			r6 = fma(K[14], r5, r11)
			r11 = (r10 * W[9][1])
			r7 = (r10 * W[11][1])
			r9 = (r10 * W[10][1])
			r12 = (r10 * W[8][1])
			r10 = fma(K[18], r5, r8)
			r5 = fma(r6, W[9][2], r11)
			r11 = fma(r6, W[11][2], r7)
			r7 = fma(r6, W[10][2], r9)
			r9 = fma(r6, W[8][2], r12)
			r6 = fma(r10, W[9][3], r5)
			r5 = fma(r10, W[11][3], r11)
			r11 = fma(r10, W[10][3], r7)
			r7 = fma(r10, W[8][3], r9)
			r9 = (r6 + W[9][4])
			r6 = (r5 + W[11][4])
			r5 = (r11 + W[10][4])
			r11 = (r7 + W[8][4])
			r3 = r11
			r4 = r9
			r1 = r5
			r2 = r6
		end
	end
	return r3, r4, r1, r2
end
return {pre = pre, vert = vert}

