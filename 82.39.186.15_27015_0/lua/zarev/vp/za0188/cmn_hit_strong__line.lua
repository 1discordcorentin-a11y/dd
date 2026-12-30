-- oink.industries
-- lua source: lua/zarev/vp/za0188/cmn_hit_strong__line.lua
local H = ...
local band = H.band
local clamp = H.clamp
local exp2 = H.exp2
local f2i = H.f2i
local fma = H.fma
local i2f = H.i2f
local mn = H.mn
local mx = H.mx
local rsq = H.rsq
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
			r2 = A.ScaleAttr[1]
			r5 = mn(0.0, r4)
			r4 = (r5 + (-0.0))
			r5 = clamp(r4, 0.0, 1.0)
			r4 = (r5 + r2)
			r5 = (1.0 / r3)
			r3 = (r1 * r5)
			r5 = A.LocalVecAttr[1]
			r2 = A.LocalVecAttr[2]
			r6 = A.LocalVecAttr[3]
			r7 = (r1 + D[2][4])
			r8 = A.EmtMat2Attr[1]
			r9 = A.EmtMat2Attr[2]
			r10 = A.EmtMat2Attr[3]
			r11 = (r1 < 0.0010000000474974513)
			r12 = A.EmtMat0Attr[1]
			r13 = A.EmtMat0Attr[2]
			r14 = A.EmtMat0Attr[3]
			r15 = A.EmtMat1Attr[1]
			r16 = A.EmtMat1Attr[2]
			r17 = A.EmtMat1Attr[3]
			r18 = ((-0.32192807338953117) * r7)
			r19 = exp2(r18)
			r18 = fma((-4.4814203520994171), r19, 4.4814203520994171)
			r19 = (0.0 - r18)
			r18 = (r19 + r7)
			r19 = (r18 * 5.0000002980232416)
			r18 = (r19 * 0)
			r19 = (r18 * 0)
			r20 = (r18 * (-1))
			r21 = (r18 * 0)
			r18 = ((-0.32192807338953117) * r7)
			r7 = exp2(r18)
			r18 = fma(r7, (-5.0000002980232416), 5.0000002980232416)
			r7 = fma(r18, r5, r19)
			r19 = fma(r18, r2, r20)
			r20 = fma(r18, r6, r21)
			r21 = (r1 * (-0.32192807338953117))
			r18 = exp2(r21)
			r21 = fma((-4.4814203520994171), r18, 4.4814203520994171)
			r18 = (0.0 - r21)
			r21 = (r1 + r18)
			r18 = (r21 * 5.0000002980232416)
			r21 = (r18 * 0)
			r18 = (r21 * 0)
			r22 = (r21 * (-1))
			r23 = (r21 * 0)
			r21 = (r1 * (-0.32192807338953117))
			r1 = exp2(r21)
			r21 = fma(r1, (-5.0000002980232416), 5.0000002980232416)
			r1 = fma(r21, r2, r22)
			r22 = fma(r21, r6, r23)
			r23 = fma(r21, r5, r18)
			r18 = r23
			r23 = r1
			r1 = r22
			if r11 then
				r11 = (r5 * r5)
				r22 = fma(r2, r2, r11)
				r11 = fma(r6, r6, r22)
				r22 = rsq(r11)
				r11 = (r22 * r5)
				r5 = (r22 * r2)
				r2 = (r22 * r6)
				r6 = fma(r11, (-0.0010000000474974513), r7)
				r11 = fma(r5, (-0.0010000000474974513), r19)
				r5 = fma(r2, (-0.0010000000474974513), r20)
				r18 = r6
				r23 = r11
				r1 = r5
			end
			r5 = (0.0 - r18)
			r18 = (r7 + r5)
			r5 = (0.0 - r23)
			r23 = (r19 + r5)
			r5 = (r18 * r12)
			r11 = (r18 * r8)
			r6 = (r18 * r15)
			r18 = (0.0 - r1)
			r1 = (r20 + r18)
			r18 = A.ScaleAttr[4]
			r2 = fma(r23, r13, r5)
			r5 = fma(r23, r9, r11)
			r11 = fma(r23, r16, r6)
			r23 = fma(r1, r14, r2)
			r2 = fma(r1, r10, r5)
			r5 = fma(r1, r17, r11)
			r1 = (0.0 + r23)
			r23 = (0.0 + r2)
			r2 = (0.0 + r5)
			r5 = A.LocalPosAttr[1]
			r11 = A.LocalPosAttr[2]
			r6 = A.LocalPosAttr[3]
			r22 = (r1 * r1)
			r21 = A.EmtMat0Attr[4]
			r24 = (r3 + 0)
			r25 = fma(r2, r2, r22)
			r22 = (r3 + (-0.20999999344348907))
			r26 = fma(r24, 0, 1)
			r27 = fma(r23, r23, r25)
			r25 = A.EmtMat1Attr[4]
			r28 = fma((-1.3461536808303156), r22, 0.8399999737739563)
			r29 = sqrt(r27)
			r27 = fma((-1.9615383843874805), r22, 1)
			r22 = fma(r7, r18, r5)
			r5 = fma(r24, (-0.76190491057848375), 1)
			r24 = fma(r19, r18, r11)
			r11 = fma(r20, r18, r6)
			r18 = (r3 >= 0)
			r6 = (r18 and 1.0 or 0.0)
			r18 = (r22 * r12)
			r30 = (r22 * r8)
			r31 = (r22 * r15)
			r22 = (r29 < 0.0010000000474974513)
			r29 = fma(r24, r13, r18)
			r18 = r1
			r1 = r2
			r2 = r23
			if r22 then
				r22 = (r7 * r8)
				r8 = (r7 * r15)
				r15 = (r7 * r12)
				r12 = fma(r19, r9, r22)
				r22 = fma(r19, r16, r8)
				r8 = fma(r19, r13, r15)
				r15 = fma(r20, r10, r12)
				r12 = fma(r20, r17, r22)
				r22 = fma(r20, r14, r8)
				r20 = (0.0 + r15)
				r15 = (0.0 + r12)
				r12 = (0.0 + r22)
				r18 = r12
				r1 = r15
				r2 = r20
			end
			r20 = (r18 * r18)
			r15 = A.EmtMat2Attr[4]
			r12 = fma(r24, r16, r31)
			r16 = fma(r11, r14, r29)
			r29 = (r3 + (-0.4699999988079071))
			r14 = (r3 >= 0.20999999344348907)
			r31 = (r14 and 1.0 or 0.0)
			r14 = fma(r1, r1, r20)
			r20 = fma(r11, r17, r12)
			r17 = (r3 >= 0.4699999988079071)
			r12 = (r17 and 1.0 or 0.0)
			K[15] = (r16 + r21)
			r21 = fma(r24, r9, r30)
			r24 = A.ScaleAttr[2]
			r30 = fma(r2, r2, r14)
			r14 = fma(r6, (-1), 1)
			r9 = rsq(r30)
			r30 = fma((-0.24528300931929867), r29, 0.49000000953674316)
			r16 = fma((-0.79245284583781606), r29, 0.49000000953674316)
			r29 = fma(r6, (-1), 1)
			r17 = (0.0 - r31)
			r22 = fma(r6, r17, r6)
			r6 = (0.0 - r12)
			r17 = fma(r31, r6, r31)
			K[10] = (r20 + r25)
			r20 = (0.0 - W[17][1])
			r25 = (K[15] + r20)
			r20 = fma(r11, r10, r21)
			r11 = fma(r5, r22, r29)
			r29 = fma(r26, r22, r14)
			r14 = (r3 >= 1)
			r3 = (r14 and 1.0 or 0.0)
			K[16] = (r9 * r1)
			r1 = (0.0 - W[17][2])
			r14 = (K[10] + r1)
			r1 = (r25 * r25)
			K[13] = (r20 + r15)
			K[14] = (r9 * r2)
			r2 = fma(r28, r17, r11)
			r11 = (0.0 - W[16][3])
			r28 = (K[16] * r11)
			r11 = fma(r27, r17, r29)
			r27 = (0.0 - r3)
			r17 = fma(r12, r27, r12)
			r12 = fma(r14, r14, r1)
			r1 = (0.0 - W[17][3])
			r14 = (K[13] + r1)
			K[19] = (r9 * r18)
			r18 = (0.0 - W[16][1])
			r9 = (K[14] * r18)
			r18 = (0.0 - W[16][2])
			r1 = (0.0 - r28)
			r28 = fma(K[14], r18, r1)
			r18 = fma(r16, r17, r11)
			r11 = fma(r30, r17, r2)
			r30 = fma(r14, r14, r12)
			r12 = (0.0 - W[16][2])
			r14 = (K[19] * r12)
			r12 = sqrt(r30)
			r30 = (0.0 - W[16][3])
			r2 = (0.0 - r9)
			r9 = fma(K[19], r30, r2)
			r30 = (r28 * r28)
			r2 = fma(r3, 0.070000000298023224, r18)
			r18 = fma(r3, 0.36000001430511475, r11)
			r3 = (0.0 - W[16][1])
			r11 = (0.0 - r14)
			r14 = fma(K[16], r3, r11)
			r3 = fma(r9, r9, r30)
			r30 = (r2 * r24)
			r2 = (r4 * r18)
			K[12] = (r12 > 10)
			r4 = fma(r14, r14, r3)
			K[7] = (r30 * D[3][3])
			r30 = rsq(r4)
			K[8] = (r2 * D[3][2])
			r2 = K[7]
			r3 = r4
			r4 = r12
			if K[12] then
				r2 = 100
			end
			if K[12] then
				r18 = (1.0 / r2)
				r3 = r18
			end
			K[11] = (r28 * r30)
			r28 = mn(r12, 10)
			K[20] = (r9 * r30)
			K[18] = (r14 * r30)
			if K[12] then
				r30 = mx(r12, 100)
				r4 = r30
			end
			K[17] = (r28 * 0.10000000000000001)
			if K[12] then
				K[9] = (r4 * r3)
			end
		end
	end
end
local function vert(px, py, pz, tu, tv, nx, ny, nz, vid)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15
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
			r3 = 1
			r2 = 0
			r4 = 0
		else
			r5 = i2f(vid)
			r6 = band(f2i(r5), 1)
			r7 = (r6 ~= 0)
			r6 = band(f2i(r5), 2)
			r5 = (r6 ~= 0)
			if r7 then
				r6 = 0.5
			else
				r6 = 0
			end
			r8 = r6
			if r5 then
				r6 = 0.5
			else
				r6 = 0
			end
			r9 = r6
			if (not r7) then
				r8 = (-0.5)
			end
			if (not r5) then
				r9 = (-0.5)
			end
			r5 = fma(0.5, (-1), r9)
			r9 = fma(0.5, 0, r8)
			r8 = (K[7] * r5)
			r5 = (K[8] * r9)
			r9 = (K[19] * r8)
			r7 = (K[16] * r8)
			r6 = (K[14] * r8)
			r8 = fma(K[11], r5, r9)
			r9 = r6
			r10 = fma(K[20], r5, r7)
			r7 = fma(K[18], r5, r6)
			r5 = (0.0 + r8)
			if K[12] then
				r9 = K[9]
			end
			r8 = (0.0 + r10)
			r10 = (0.0 + r7)
			r7 = fma(K[17], r5, K[15])
			r6 = r7
			if K[12] then
				r7 = fma(r5, r9, K[15])
				r6 = r7
			end
			r7 = fma(K[17], r8, K[10])
			r5 = r7
			if K[12] then
				r7 = fma(r8, r9, K[10])
				r5 = r7
			end
			r7 = fma(K[17], r10, K[13])
			r8 = r7
			if K[12] then
				r7 = fma(r10, r9, K[13])
				r8 = r7
			end
			r7 = (r6 * W[0][1])
			r9 = (r6 * W[1][1])
			r10 = (r6 * W[2][1])
			r11 = (r6 * W[9][1])
			r12 = (r6 * W[8][1])
			r13 = fma(r5, W[0][2], r7)
			r7 = fma(r5, W[1][2], r9)
			r9 = fma(r5, W[2][2], r10)
			r10 = (r6 * W[3][1])
			r14 = fma(r5, W[8][2], r12)
			r12 = fma(r8, W[0][3], r13)
			r13 = fma(r8, W[1][3], r7)
			r7 = fma(r8, W[2][3], r9)
			r9 = fma(r5, W[3][2], r10)
			r10 = fma(r8, W[8][3], r14)
			r14 = (r12 + W[0][4])
			r12 = (r13 + W[1][4])
			r13 = (r7 + W[2][4])
			r7 = fma(r8, W[3][3], r9)
			r9 = (r14 * W[7][1])
			r15 = (r14 * W[6][1])
			r14 = (r13 + 0.25)
			r13 = (r7 + W[3][4])
			r7 = fma(r12, W[7][2], r9)
			r9 = fma(r12, W[6][2], r15)
			r15 = (r6 * W[11][1])
			r6 = fma(r5, W[9][2], r11)
			r11 = fma(r14, W[7][3], r7)
			r7 = fma(r14, W[6][3], r9)
			r14 = fma(r5, W[11][2], r15)
			r15 = fma(r8, W[9][3], r6)
			r6 = fma(r13, W[7][4], r11)
			r11 = fma(r13, W[6][4], r7)
			r13 = (1.0 / r6)
			r6 = fma(r8, W[11][3], r14)
			r14 = (r15 + W[9][4])
			r15 = (r6 + W[11][4])
			r6 = (r11 * r13)
			r11 = (r10 + W[8][4])
			r10 = (r6 * r15)
			r4 = r11
			r2 = r14
			r1 = r10
			r3 = r15
		end
	end
	return r4, r2, r1, r3
end
return {pre = pre, vert = vert}

